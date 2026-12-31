// Independent in-browser WebCrypto verifier and entrant ticket-range lookup for completed lottery draws on /prizes/.
// Same-origin fetch only (CSP connect-src 'self'); zero inline styles; progressive enhancement.
(() => {
  const sections = document.querySelectorAll("[data-lottery-results][data-lottery-json]");
  if (!sections.length) return;

  async function sha256Hex(text) {
    const bytes = new TextEncoder().encode(text);
    const buf = await crypto.subtle.digest("SHA-256", bytes);
    return Array.from(new Uint8Array(buf))
      .map((b) => b.toString(16).padStart(2, "0"))
      .join("");
  }

  function serializeEntrants(entrants) {
    const clean = entrants
      .map((e) => ({
        id: e.id,
        login: e.login,
        centipoints: e.centipoints,
        tickets: Math.floor(e.centipoints / 100),
      }))
      .filter((e) => e.tickets >= 1)
      .sort((a, b) => a.id - b.id);
    return { clean, json: `${JSON.stringify(clean, null, 2)}\n` };
  }

  function fmtInt(n) {
    return Number(n).toLocaleString("en-US");
  }

  async function auditSection(section) {
    const url = section.getAttribute("data-lottery-json");
    const statusEl = section.querySelector("[data-lottery-verify-status]");
    const lookupWrap = section.querySelector("[data-lottery-lookup]");
    const input = section.querySelector("[data-lottery-lookup-input]");
    const out = section.querySelector("[data-lottery-lookup-output]");
    if (!url || !statusEl) return;

    if (!window.crypto || !window.crypto.subtle || typeof BigInt !== "function") {
      statusEl.textContent = "Browser audit unavailable (requires WebCrypto and BigInt); use the CLI verifier below.";
      return;
    }

    try {
      const res = await fetch(url, { headers: { accept: "application/json" } });
      if (!res.ok) throw new Error(`HTTP ${res.status} loading ${url}`);
      const data = await res.json();
      const { clean, json } = serializeEntrants(Array.isArray(data.entrants) ? data.entrants : []);
      const computedEntrantsSha = await sha256Hex(json);
      if (computedEntrantsSha !== data.entrantsSha256) {
        statusEl.setAttribute("data-verify-state", "mismatch");
        statusEl.textContent = `Audit mismatch: computed entrants SHA-256 (${computedEntrantsSha.slice(0, 12)}) does not match published digest.`;
        return;
      }

      const blocks = Array.isArray(data.blocks) ? data.blocks : [];
      const publishedDraws = Array.isArray(data.draws) ? data.draws : [];
      let pool = clean.map((e) => ({ id: e.id, login: e.login, tickets: e.tickets }));
      const perDrawPools = [];

      for (let i = 0; i < blocks.length; i++) {
        const blk = blocks[i];
        const blockHash = String(blk.blockHash || "").trim().toLowerCase();
        const computedDigest = await sha256Hex(blockHash);
        if (computedDigest !== String(blk.digestHex || "").toLowerCase()) {
          statusEl.setAttribute("data-verify-state", "mismatch");
          statusEl.textContent = `Audit mismatch on Draw #${i + 1}: SHA-256(block_hash) did not match.`;
          return;
        }
        const remainingTickets = pool.reduce((sum, e) => sum + e.tickets, 0);
        if (remainingTickets <= 0) break;
        const winningTicket = Number(BigInt(`0x${computedDigest}`) % BigInt(remainingTickets));
        let cursor = 0;
        let winner = null;
        const ranges = [];
        for (const e of pool) {
          const rangeStart = cursor;
          const rangeEnd = cursor + e.tickets;
          ranges.push({ id: e.id, login: e.login, tickets: e.tickets, rangeStart, rangeEnd });
          if (winningTicket >= rangeStart && winningTicket < rangeEnd) {
            winner = { id: e.id, login: e.login, tickets: e.tickets, rangeStart, rangeEnd };
          }
          cursor = rangeEnd;
        }
        const pub = publishedDraws[i];
        if (
          !winner ||
          !pub ||
          pub.winningTicket !== winningTicket ||
          pub.remainingTickets !== remainingTickets ||
          pub.winner.id !== winner.id ||
          pub.winner.rangeStart !== winner.rangeStart ||
          pub.winner.rangeEnd !== winner.rangeEnd
        ) {
          statusEl.setAttribute("data-verify-state", "mismatch");
          statusEl.textContent = `Audit mismatch on Draw #${i + 1}: recomputed winner did not match published draw.`;
          return;
        }
        perDrawPools.push({
          draw: i + 1,
          blockHeight: blk.height,
          remainingTickets,
          winningTicket,
          winnerId: winner.id,
          ranges,
        });
        pool = pool.filter((e) => e.id !== winner.id);
      }

      statusEl.setAttribute("data-verify-state", "verified");
      if (perDrawPools.length === 0) {
        statusEl.textContent = `Browser audit passed: frozen entrants SHA-256 verified locally (${fmtInt(clean.length)} entrants, ${fmtInt(data.totalTickets)} tickets); awaiting Bitcoin blocks H..H+4.`;
      } else {
        statusEl.textContent = `Browser audit passed: entrants SHA-256 and ${perDrawPools.length} of 5 mined block draws verified locally with WebCrypto.`;
      }

      if (lookupWrap && input && out && clean.length > 0) {
        lookupWrap.hidden = false;
        const updateLookup = () => {
          const q = input.value.trim().replace(/^@/, "").toLowerCase();
          if (!q) {
            out.textContent = "";
            return;
          }
          const match = clean.find(
            (e) => e.login.toLowerCase() === q || String(e.id) === q,
          );
          if (!match) {
            out.textContent = `No eligible entrant matching "${input.value.trim()}" (requires at least 1 full point).`;
            return;
          }
          if (perDrawPools.length === 0) {
            let cursor = 0;
            let start = 0;
            for (const e of clean) {
              if (e.id === match.id) {
                start = cursor;
                break;
              }
              cursor += e.tickets;
            }
            out.textContent = `@${match.login} (ID ${match.id}): ${fmtInt(match.tickets)} tickets, Draw #1 range [${fmtInt(start)}, ${fmtInt(start + match.tickets)}) out of ${fmtInt(data.totalTickets)} total tickets.`;
            return;
          }
          const parts = [];
          let wonAt = null;
          for (const d of perDrawPools) {
            if (wonAt !== null) {
              parts.push(`Draw #${d.draw}: removed after winning Draw #${wonAt}`);
              continue;
            }
            const r = d.ranges.find((x) => x.id === match.id);
            if (!r) continue;
            if (d.winnerId === match.id) {
              wonAt = d.draw;
              parts.push(`Draw #${d.draw} (Block #${fmtInt(d.blockHeight)}): WON with ticket ${fmtInt(d.winningTicket)} in [${fmtInt(r.rangeStart)}, ${fmtInt(r.rangeEnd)})`);
            } else {
              parts.push(`Draw #${d.draw} (Block #${fmtInt(d.blockHeight)}): [${fmtInt(r.rangeStart)}, ${fmtInt(r.rangeEnd)}) vs winning ticket ${fmtInt(d.winningTicket)} / ${fmtInt(d.remainingTickets)}`);
            }
          }
          out.textContent = `@${match.login} (ID ${match.id}, ${fmtInt(match.tickets)} tickets) — ${parts.join(" · ")}`;
        };
        input.addEventListener("input", updateLookup);
      }
    } catch (err) {
      statusEl.setAttribute("data-verify-state", "error");
      statusEl.textContent = `Browser audit could not load draw JSON (${err instanceof Error ? err.message : String(err)}); use the CLI verifier below.`;
    }
  }

  for (const s of sections) void auditSection(s);
})();
