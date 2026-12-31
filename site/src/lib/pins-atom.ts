// Pure Atom 1.0 feed builder for baseline pins (#124779).
// Kept free of data.ts runtime imports so unit tests can verify feed entry stability without loading records.

// eslint-disable-next-line no-control-regex
const XML10_ILLEGAL_RE = /[\u0000-\u0008\u000B\u000C\u000E-\u001F\uFFFE\uFFFF]/g;
const clean = (s: string) => s.toWellFormed().replace(XML10_ILLEGAL_RE, "");
const esc = (s: string) => clean(s).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
const tagPart = (s: string) => encodeURIComponent(clean(s));
const iso = (s: string) => {
  const t = Date.parse(s);
  return Number.isFinite(t) ? new Date(t).toISOString() : "1970-01-01T00:00:00.000Z";
};

export interface PinFeedItem {
  id: string;
  baseline: string;
  key: string;
  title: string;
  repo: string;
  commit: string;
  role?: string;
  license?: string;
  datePinned: string;
  changedSincePrevious?: string;
}

/** Atom 1.0 feed announcing pinned upstream repositories and commits so agents need not poll (#124779). */
export function pinsAtomFeed(
  origin: string,
  pins: PinFeedItem[],
  fallbackTime: string,
  selfPath = "/baseline/pins.xml",
  alternatePath = "/baseline/",
): Response {
  const sorted = [...pins].sort((a, b) => {
    const dt = Date.parse(b.datePinned) - Date.parse(a.datePinned);
    if (Number.isFinite(dt) && dt !== 0) return dt;
    return b.id.localeCompare(a.id);
  });
  const updated = sorted[0] ? iso(sorted[0].datePinned) : iso(fallbackTime);
  const host = new URL(origin).host;
  const entries = sorted.slice(0, 200).map((p) => {
    const id = `tag:${host},2026:pin:${tagPart(p.id)}:${tagPart(p.commit)}`;
    const link = `${origin}/node/${encodeURIComponent(p.id)}/`;
    const shortCommit = clean(p.commit).slice(0, 12);
    const title = `${p.id} (${p.baseline}): ${p.repo}@${shortCommit}`;
    const summaryParts = [
      p.title,
      `Baseline: ${p.baseline}`,
      `Repo: ${p.repo}`,
      `Commit: ${p.commit}`,
      p.license ? `License: ${p.license}` : null,
      p.role ? `Role: ${p.role}` : null,
      p.changedSincePrevious ? `Changed: ${p.changedSincePrevious}` : null,
    ].filter((x): x is string => Boolean(x));
    return `  <entry>
    <id>${id}</id>
    <title>${esc(title)}</title>
    <updated>${iso(p.datePinned)}</updated>
    <author><name>maintainers</name></author>
    <link href="${esc(link)}"/>
    <summary type="text">${esc(summaryParts.join(" · "))}</summary>
  </entry>`;
  });
  const xml = `<?xml version="1.0" encoding="utf-8"?>
<feed xmlns="http://www.w3.org/2005/Atom">
  <title>${esc("shrincs.review: baseline pins")}</title>
  <id>${esc(origin + selfPath)}</id>
  <link rel="self" href="${esc(origin + selfPath)}"/>
  <link rel="alternate" href="${esc(origin + alternatePath)}"/>
  <updated>${updated}</updated>
${entries.join("\n")}
</feed>
`;
  return new Response(xml, { headers: { "content-type": "application/atom+xml; charset=utf-8" } });
}
