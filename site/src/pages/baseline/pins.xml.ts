// Atom 1.0 feed of baseline and external pins so agents can subscribe to new commits without polling (#124779).
import type { APIRoute } from "astro";
import { config } from "../../lib/config.ts";
import { repo, snapshotTime } from "../../lib/data.ts";
import { pinsAtomFeed } from "../../lib/pins-atom.ts";

export const GET: APIRoute = () =>
  pinsAtomFeed(
    config.siteOrigin,
    repo.pins.map((p) => ({
      id: String(p.data.id),
      baseline: String(p.data.baseline),
      key: String(p.data.key),
      title: String(p.data.title),
      repo: String(p.data.repo),
      commit: String(p.data.commit),
      role: p.data.role ? String(p.data.role) : undefined,
      license: p.data.license ? String(p.data.license) : undefined,
      datePinned: String(p.data.date_pinned ?? snapshotTime),
      changedSincePrevious: p.data.changed_since_previous ? String(p.data.changed_since_previous) : undefined,
    })),
    snapshotTime,
  );
