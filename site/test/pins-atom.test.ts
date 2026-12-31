import { describe, expect, it } from "vitest";
import { pinsAtomFeed, type PinFeedItem } from "../src/lib/pins-atom.ts";

const pin = (overrides: Partial<PinFeedItem> = {}): PinFeedItem => ({
  id: "PIN-R4-bip",
  baseline: "R4",
  key: "bip",
  title: "SHRINCS BIP",
  repo: "SHRINCS/bips",
  commit: "7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de",
  role: "Primary specification",
  license: "CC0-1.0 OR MIT",
  datePinned: "2026-12-14",
  changedSincePrevious: "Carried from R3.",
  ...overrides,
});

describe("Pins Atom feed (#124779)", () => {
  it("orders pins newest date_pinned first with stable commit-scoped tag URIs", async () => {
    const older = pin({ id: "PIN-R4-bip", datePinned: "2026-12-14" });
    const newer = pin({
      id: "PIN-R4-anthropic-000015",
      key: "anthropic-000015",
      title: "Processor model",
      repo: "anthropics/crypto-notes",
      commit: "a9d52cd52f439085d5bcb306a8c318cd258878e9",
      datePinned: "2026-12-27",
      changedSincePrevious: "Added processor model pin.",
    });
    const res = pinsAtomFeed("https://shrincs.review", [older, newer], "2026-12-27T00:00:00Z");
    expect(res.headers.get("content-type")).toBe("application/atom+xml; charset=utf-8");
    const xml = await res.text();
    expect(xml).toContain('<feed xmlns="http://www.w3.org/2005/Atom">');
    expect(xml).toContain('<link rel="self" href="https://shrincs.review/baseline/pins.xml"/>');
    expect(xml).toContain('<link rel="alternate" href="https://shrincs.review/baseline/"/>');
    expect(xml).toContain("<updated>2026-12-27T00:00:00.000Z</updated>");
    const ids = [...xml.matchAll(/<id>(tag:[^<]+)<\/id>/g)].map((m) => m[1]);
    expect(ids).toEqual([
      "tag:shrincs.review,2026:pin:PIN-R4-anthropic-000015:a9d52cd52f439085d5bcb306a8c318cd258878e9",
      "tag:shrincs.review,2026:pin:PIN-R4-bip:7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de",
    ]);
    expect(xml).toContain("<title>PIN-R4-anthropic-000015 (R4): anthropics/crypto-notes@a9d52cd52f43</title>");
    expect(xml).toContain('<link href="https://shrincs.review/node/PIN-R4-anthropic-000015/"/>');
  });

  it("escapes XML special characters and strips illegal XML 1.0 control characters", async () => {
    const nasty = pin({
      id: "PIN-EXT-test",
      baseline: "EXT",
      title: "A & B <tag> \u0007 \uD800",
      changedSincePrevious: 'Quote "here" & <there>',
    });
    const xml = await pinsAtomFeed("https://shrincs.review", [nasty], "2026-12-27T00:00:00Z").text();
    expect(xml).toContain("A &amp; B &lt;tag&gt;");
    expect(xml).toContain("Quote &quot;here&quot; &amp; &lt;there&gt;");
    expect(xml).not.toContain("\u0007");
  });

  it("falls back to snapshotTime when no pins are present", async () => {
    const xml = await pinsAtomFeed("https://shrincs.review", [], "2026-12-27T12:34:56Z").text();
    expect(xml).toContain("<updated>2026-12-27T12:34:56.000Z</updated>");
  });
});
