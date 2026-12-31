// The site deployer deletes a bounded slice of stale keys per run and carries the rest in its saved state, so a
// build that drops a few hundred thousand pages (ADR 0050 Phase 1b) is cleaned up over several deploys instead of
// one run that cannot finish in 900 s. Fixtures follow site-deployer-mirror-cache.test.ts.
import { createHash, generateKeyPairSync, sign, type KeyObject } from "node:crypto";
import { gunzipSync, gzipSync } from "node:zlib";
import { describe, expect, it } from "vitest";
import * as d from "../site-deployer/der.ts";
import { FULCIO, GITHUB_ACTIONS_ISSUER, IN_TOTO_PAYLOAD_TYPE, IN_TOTO_STATEMENT_V1, SLSA_PROVENANCE_V1, loadTrustedRoots, pae, type TrustedRoot } from "../site-deployer/attestation.ts";
import { BUNDLE_ASSET, DELETE_BATCH_KEYS, DELETE_TIME_BUDGET_MS, MAX_DELETES_PER_RUN, POINTER_ASSET, SITE_ASSET, UNKNOWN_CONTENT_HASH, deploy, type DeployConfig, type DeployDeps, type GithubPort, type ReleaseAsset, type StorePort } from "../site-deployer/handler.ts";
import { storePort } from "../site-deployer/main.ts";
import { STATE_KEY_NAME, decodeDeployStateNdjsonGz, encodeDeployStateNdjsonGz } from "../site-deployer/state.ts";
import { makeTar, type SiteFile } from "../site-deployer/untar.ts";
import { DeleteObjectsKeyError, S3ObjectStore } from "../lib/aws/s3.ts";
import { describeCommand } from "../lib/aws/sdk.ts";


const REPO = "shrincsnet/shrincs.review";
const WORKFLOW = ".github/workflows/site.yml";
const SHA1 = "1111111111111111111111111111111111111111";
const SHA2 = "2222222222222222222222222222222222222222";
const T0 = new Date("2026-12-10T12:00:00Z");
const MIN = 60_000;
const YEAR = 365 * 24 * 3600_000;

const ec = () => generateKeyPairSync("ec", { namedCurve: "prime256v1" });
const ECDSA_SHA256 = d.seq(d.oid("1.2.840.10045.4.3.2"));
const dn = (cn?: string) => (cn ? d.seq(d.set(d.seq(d.oid("2.5.4.3"), d.utf8(cn)))) : d.seq());
const ext = (id: string, value: Uint8Array, critical = false) => d.seq(d.oid(id), ...(critical ? [d.bool(true)] : []), d.octets(value));
let serial = 1;

interface CertSpec {
  subject?: string;
  issuer: string;
  issuerKey: KeyObject;
  publicKey: KeyObject;
  notBefore: Date;
  notAfter: Date;
  ca?: boolean;
  extensions?: Uint8Array[];
}

function makeCert(s: CertSpec): Uint8Array {
  const exts = [...(s.extensions ?? [])];
  if (s.ca) exts.push(ext("2.5.29.19", d.seq(d.bool(true)), true), ext("2.5.29.15", d.bitString(Uint8Array.of(0x06), 1), true));
  const spki = new Uint8Array(s.publicKey.export({ type: "spki", format: "der" }));
  const tbs = d.seq(d.ctx(0, d.int(2)), d.int(serial++), ECDSA_SHA256, dn(s.issuer), d.seq(d.utcTime(s.notBefore), d.utcTime(s.notAfter)), dn(s.subject), spki, d.ctx(3, d.seq(...exts)));
  return d.seq(tbs, ECDSA_SHA256, d.bitString(new Uint8Array(sign("sha256", tbs, s.issuerKey))));
}

const b64 = (b: Uint8Array | string) => Buffer.from(b).toString("base64");
const sha256hex = (b: Uint8Array) => createHash("sha256").update(b).digest("hex");

function makeCa(cn: string) {
  const root = ec();
  const inter = ec();
  const rootDer = makeCert({ subject: `${cn} root`, issuer: `${cn} root`, issuerKey: root.privateKey, publicKey: root.publicKey, notBefore: new Date(T0.getTime() - YEAR), notAfter: new Date(T0.getTime() + YEAR), ca: true });
  const interDer = makeCert({ subject: `${cn} intermediate`, issuer: `${cn} root`, issuerKey: root.privateKey, publicKey: inter.publicKey, notBefore: new Date(T0.getTime() - YEAR), notAfter: new Date(T0.getTime() + YEAR), ca: true });
  return { cn, root, inter, rootDer, interDer };
}

const FULCIO_CA = makeCa("test-fulcio");
const TSA = makeCa("test-tsa");
const TSA_LEAF = ec();
const TSA_LEAF_DER = makeCert({ subject: "test-tsa signer", issuer: "test-tsa intermediate", issuerKey: TSA.inter.privateKey, publicKey: TSA_LEAF.publicKey, notBefore: new Date(T0.getTime() - YEAR), notAfter: new Date(T0.getTime() + YEAR) });

const TRUSTED: TrustedRoot = {
  mediaType: "application/vnd.dev.sigstore.trustedroot+json;version=0.1",
  certificateAuthorities: [{ certChain: { certificates: [{ rawBytes: b64(FULCIO_CA.interDer) }, { rawBytes: b64(FULCIO_CA.rootDer) }] }, validFor: { start: "2025-01-01T00:00:00Z" } }],
  timestampAuthorities: [{ certChain: { certificates: [{ rawBytes: b64(TSA_LEAF_DER) }, { rawBytes: b64(TSA.interDer) }, { rawBytes: b64(TSA.rootDer) }] }, validFor: { start: "2025-01-01T00:00:00Z" } }],
  tlogs: [],
};
const ROOTS = loadTrustedRoots([TRUSTED]);

function leafCert(key: KeyObject, sha: string, runId: number) {
  const signer = `https://github.com/${REPO}/${WORKFLOW}@refs/heads/main`;
  const extensions = [
    ext("2.5.29.15", d.bitString(Uint8Array.of(0x80), 7), true),
    ext("2.5.29.37", d.seq(d.oid("1.3.6.1.5.5.7.3.3"))),
    ext("2.5.29.17", d.seq(d.tlv(0x86, new TextEncoder().encode(signer))), true),
    ext(FULCIO.issuer, d.utf8(GITHUB_ACTIONS_ISSUER)),
    ext(FULCIO.buildSignerUri, d.utf8(signer)),
    ext(FULCIO.runnerEnvironment, d.utf8("github-hosted")),
    ext(FULCIO.sourceRepositoryUri, d.utf8(`https://github.com/${REPO}`)),
    ext(FULCIO.sourceRepositoryDigest, d.utf8(sha)),
    ext(FULCIO.sourceRepositoryRef, d.utf8("refs/heads/main")),
    ext(FULCIO.buildConfigUri, d.utf8(signer)),
    ext(FULCIO.buildTrigger, d.utf8("push")),
    ext(FULCIO.runInvocationUri, d.utf8(`https://github.com/${REPO}/actions/runs/${runId}/attempts/1`)),
  ];
  return makeCert({ issuer: `${FULCIO_CA.cn} intermediate`, issuerKey: FULCIO_CA.inter.privateKey, publicKey: key, notBefore: new Date(T0.getTime() - MIN), notAfter: new Date(T0.getTime() + 10 * MIN), extensions });
}

function rfc3161(signature: Uint8Array, at: Date): Uint8Array {
  const sha256 = d.seq(d.oid("2.16.840.1.101.3.4.2.1"));
  const tstInfo = d.seq(d.int(1), d.oid("1.3.6.1.4.1.99999.1"), d.seq(sha256, d.octets(createHash("sha256").update(signature).digest())), d.int(serial++), d.generalizedTime(at));
  const attrs = [d.seq(d.oid("1.2.840.113549.1.9.3"), d.set(d.oid("1.2.840.113549.1.9.16.1.4"))), d.seq(d.oid("1.2.840.113549.1.9.4"), d.set(d.octets(createHash("sha256").update(tstInfo).digest())))];
  const sig = new Uint8Array(sign("sha256", d.tlv(0x31, ...attrs), TSA_LEAF.privateKey));
  const signerInfo = d.seq(d.int(1), d.seq(dn("test-tsa intermediate"), d.int(1)), sha256, d.tlv(0xa0, ...attrs), ECDSA_SHA256, d.octets(sig));
  const signedData = d.seq(d.int(3), d.set(sha256), d.seq(d.oid("1.2.840.113549.1.9.16.1.4"), d.ctx(0, d.octets(tstInfo))), d.set(signerInfo));
  return d.seq(d.oid("1.2.840.113549.1.7.2"), d.ctx(0, signedData));
}

function makeBundle(digest: string, sha: string, runId: number): string {
  const key = ec();
  const leafDer = leafCert(key.publicKey, sha, runId);
  const statement = {
    _type: IN_TOTO_STATEMENT_V1,
    subject: [{ name: SITE_ASSET, digest: { sha256: digest } }],
    predicateType: SLSA_PROVENANCE_V1,
    predicate: {
      buildDefinition: {
        buildType: "https://actions.github.io/buildtypes/workflow/v1",
        externalParameters: { workflow: { ref: "refs/heads/main", repository: `https://github.com/${REPO}`, path: WORKFLOW } },
        resolvedDependencies: [{ uri: `git+https://github.com/${REPO}@refs/heads/main`, digest: { gitCommit: sha } }],
      },
    },
  };
  const payload = Buffer.from(JSON.stringify(statement));
  const sig = new Uint8Array(sign("sha256", pae(IN_TOTO_PAYLOAD_TYPE, payload), key.privateKey));
  const vm = { certificate: { rawBytes: b64(leafDer) }, tlogEntries: [], timestampVerificationData: { rfc3161Timestamps: [{ signedTimestamp: b64(rfc3161(sig, T0)) }] } };
  return JSON.stringify({ mediaType: "application/vnd.dev.sigstore.bundle.v0.3+json", verificationMaterial: vm, dsseEnvelope: { payload: b64(payload), payloadType: IN_TOTO_PAYLOAD_TYPE, signatures: [{ sig: b64(sig), keyid: "" }] } });
}

class FakeGithub implements GithubPort {
  assets = new Map<string, Uint8Array>();
  status: Record<string, "ahead" | "behind" | "identical" | "diverged"> = {};
  async getRelease() {
    return { assets: [...this.assets.entries()].map(([name, b], i): ReleaseAsset => ({ id: i + 1, name, size: b.length, uploader: "github-actions[bot]" })) };
  }
  async downloadAsset(a: ReleaseAsset) {
    return this.assets.get(a.name)!;
  }
  async compare(base: string, head: string) {
    return this.status[`${base}...${head}`] ?? "diverged";
  }
  publish(o: { sha: string; runId: number; files: Record<string, string> }) {
    const tgz = gzipSync(makeTar(Object.entries(o.files).map(([name, body]) => ({ name: `./${name}`, body }))));
    const digest = sha256hex(tgz);
    this.assets.set(SITE_ASSET, tgz);
    this.assets.set(BUNDLE_ASSET, Buffer.from(makeBundle(digest, o.sha, o.runId)));
    this.assets.set(POINTER_ASSET, Buffer.from(JSON.stringify({ sha: o.sha, run_id: o.runId, digest: `sha256:${digest}` })));
  }
}

const SHA3 = "3333333333333333333333333333333333333333";
const SHA4 = "4444444444444444444444444444444444444444";
const STATE = `site/_deploy/${STATE_KEY_NAME}`;
const now = () => T0;
/** Header fields the deployer wrote before this change; a state with only these is readable by the old code. */
const OLD_HEADER_FIELDS = ["schema", "sha", "digest", "run_id", "updated_at", "deployed_at", "signed_at", "file_count", "retired_assets"];

class FakeStore implements StorePort {
  objects = new Map<string, { body: Uint8Array; etag: string }>();
  /** Keys of each delete call, in order. */
  calls: string[][] = [];
  /** Keys S3 reports an error for (left in place). */
  refuse = new Set<string>();
  onDelete: () => void = () => {};
  private n = 0;
  async get(key: string) {
    const o = this.objects.get(key);
    return o ? { body: o.body, etag: o.etag } : undefined;
  }
  async putState(key: string, body: string | Uint8Array, ifMatch: string | undefined) {
    const cur = this.objects.get(key);
    if (ifMatch === undefined ? cur !== undefined : cur?.etag !== ifMatch) throw new Error("PreconditionFailed");
    this.objects.set(key, { body: Buffer.from(body), etag: `e${++this.n}` });
  }
  async list(prefix: string) {
    return [...this.objects.keys()].filter((k) => k.startsWith(prefix));
  }
  async put(o: { key: string; body: Uint8Array }) {
    this.objects.set(o.key, { body: o.body, etag: `e${++this.n}` });
  }
  async delete(keys: string[]) {
    this.calls.push([...keys]);
    this.onDelete();
    const failed = keys.filter((k) => this.refuse.has(k));
    for (const k of keys) if (!this.refuse.has(k)) this.objects.delete(k);
    return failed.length > 0 ? { failed, reason: `refused ${failed.length}` } : undefined;
  }
  siteKeys() {
    return [...this.objects.keys()].filter((k) => k.startsWith("site/") && !k.startsWith("site/_deploy/")).sort();
  }
}

const CFG: DeployConfig = { repo: REPO, sitePrefix: "site/", releaseTag: "site-current", workflowPath: WORKFLOW };

function setup() {
  const github = new FakeGithub();
  const store = new FakeStore();
  const invalidations: string[][] = [];
  const logs: { msg: string; fields?: Record<string, unknown> }[] = [];
  const cdn = { invalidate: async (paths: string[]) => void invalidations.push(paths) };
  const uploadPhase = async (files: readonly SiteFile[], put: (file: SiteFile) => Promise<void>) => {
    for (const f of files) await put(f);
  };
  const deps: DeployDeps = { github, store, uploadPhase, cdn, roots: ROOTS, log: (msg, fields) => void logs.push({ msg, fields }) };
  return { github, store, invalidations, logs, deps };
}

const nodePages = (n: number, tag = "v1") => Object.fromEntries(Array.from({ length: n }, (_, i) => [`node/TASK-${String(i).padStart(6, "0")}/index.html`, `${tag} ${i}`]));
const readState = async (store: FakeStore) => decodeDeployStateNdjsonGz(store.objects.get(STATE)!.body);
const headerFields = (store: FakeStore) => Object.keys(JSON.parse(gunzipSync(store.objects.get(STATE)!.body).toString("utf8").split("\n", 1)[0]!));
const deployedLog = (logs: { msg: string; fields?: Record<string, unknown> }[]) => logs.filter((l) => l.msg === "deployed").at(-1)!.fields!;

describe("site-deployer delete cap", () => {
  it("sizes the cap and the time budget against the 900 s Lambda limit", () => {
    expect(DELETE_BATCH_KEYS).toBe(1000);
    expect(MAX_DELETES_PER_RUN).toBe(100_000);
    // 100 calls at the slow end of the measured rate (2.9 s) beside a 210 s upload phase stay well under the budget.
    expect(210_000 + (MAX_DELETES_PER_RUN / DELETE_BATCH_KEYS) * 2_900).toBeLessThan(DELETE_TIME_BUDGET_MS);
    expect(900_000 - DELETE_TIME_BUDGET_MS).toBeGreaterThanOrEqual(300_000);
  });

  it("deletes at most the cap, reachable pages first, saves the rest in state and finishes them on later deploys", async () => {
    const s = setup();
    const home = { "index.html": "home 1" };
    const removedOther = { "people/alice/index.html": "alice", "zz-old.html": "old" };
    s.github.publish({ sha: SHA1, runId: 4242, files: { ...home, ...nodePages(2_600), ...removedOther } });
    expect(await deploy(CFG, s.deps, now)).toMatchObject({ outcome: "deployed", uploaded: 2_603, deleted: 0 });
    const before = await readState(s.store);

    // Phase 1b-style build: every node page and two other pages leave the archive.
    const cfg = { ...CFG, maxDeletesPerRun: 1_500 };
    s.github.status[`${SHA1}...${SHA2}`] = "ahead";
    s.github.publish({ sha: SHA2, runId: 4243, files: { "index.html": "home 2" } });
    const r2 = await deploy(cfg, s.deps, now);
    expect(r2).toMatchObject({ outcome: "deployed", sha: SHA2, uploaded: 1, deleted: 1_500, carried_deletes: 1_102 });
    expect(s.store.calls.map((c) => c.length)).toEqual([1_000, 500]);
    // Pages CloudFront can still serve go first; /node/* is answered by the API, so its S3 copies wait.
    expect(s.store.calls[0]!.slice(0, 2).sort()).toEqual(["site/people/alice/index.html", "site/zz-old.html"]);
    expect(s.store.objects.has("site/people/alice/index.html") || s.store.objects.has("site/zz-old.html")).toBe(false);
    expect(s.store.siteKeys().filter((k) => k.startsWith("site/node/"))).toHaveLength(1_102);
    expect(deployedLog(s.logs)).toMatchObject({ deleted: 1_500, carried_deletes: 1_102 });
    // Only what was deleted is invalidated.
    expect(s.invalidations.at(-1)).toEqual(["/", "/index.html", "/node/*", "/people/*", "/zz-old", "/zz-old.html"]);

    // The state written at the cap is the new build plus the carried keys, each with the hash it was uploaded with.
    const mid = await readState(s.store);
    expect(mid.sha).toBe(SHA2);
    expect(mid.files.size).toBe(1 + 1_102);
    for (const k of s.store.siteKeys().filter((k) => k.startsWith("site/node/"))) {
      const rel = k.slice("site/".length);
      expect(mid.files.get(rel)).toBe(before.files.get(rel));
    }
    expect(OLD_HEADER_FIELDS).toEqual(expect.arrayContaining(headerFields(s.store)));

    // The next build finishes the deletes; nothing is uploaded again but the changed home page.
    s.github.status[`${SHA2}...${SHA3}`] = "ahead";
    s.github.publish({ sha: SHA3, runId: 4244, files: { "index.html": "home 3" } });
    const r3 = await deploy(cfg, s.deps, now);
    expect(r3).toMatchObject({ outcome: "deployed", sha: SHA3, uploaded: 1, deleted: 1_102 });
    expect(r3).not.toHaveProperty("carried_deletes");
    expect(deployedLog(s.logs)).toMatchObject({ deleted: 1_102, carried_deletes: 0 });
    expect(s.store.siteKeys()).toEqual(["site/index.html"]);
    expect([...(await readState(s.store)).files.keys()]).toEqual(["index.html"]);
  });

  it("finishes 352,700 deletes at the production cap over four deploys", async () => {
    // Regression: `carried.push(...rest)` passed ~250,000 arguments in one call and overflowed the stack before the
    // state was saved, so every later run deleted the same first slice and failed again.
    const s = setup();
    s.github.publish({ sha: SHA1, runId: 4242, files: { "index.html": "home 1" } });
    expect(await deploy(CFG, s.deps, now)).toMatchObject({ outcome: "deployed", uploaded: 1 });
    const total = 352_700;
    const state = await readState(s.store);
    const files = new Map(state.files);
    for (let i = 0; i < total; i++) {
      const rel = `node/TASK-${String(i).padStart(6, "0")}/index.html`;
      files.set(rel, "a".repeat(64));
      s.store.objects.set(`site/${rel}`, { body: new Uint8Array(0), etag: "seed" });
    }
    s.store.objects.set(STATE, { body: await encodeDeployStateNdjsonGz({ ...state, files }), etag: "seed" });

    const shas = [SHA1, SHA2, SHA3, SHA4, "5555555555555555555555555555555555555555"];
    let left = total;
    for (let i = 1; i < shas.length; i++) {
      s.github.status[`${shas[i - 1]}...${shas[i]}`] = "ahead";
      s.github.publish({ sha: shas[i]!, runId: 4242 + i, files: { "index.html": `home ${i + 1}` } });
      const deleted = Math.min(left, MAX_DELETES_PER_RUN);
      left -= deleted;
      expect(await deploy(CFG, s.deps, now)).toMatchObject({ outcome: "deployed", sha: shas[i], uploaded: 1, deleted });
      expect(deployedLog(s.logs)).toMatchObject({ deleted, carried_deletes: left });
      expect((await readState(s.store)).files.size).toBe(1 + left);
    }
    expect(s.store.siteKeys()).toEqual(["site/index.html"]);
  }, 60_000);

  it("starts no delete call after the time budget and still saves state", async () => {
    const s = setup();
    let t = T0.getTime();
    const clock = () => new Date(t);
    s.store.onDelete = () => void (t += 200_000);
    s.github.publish({ sha: SHA1, runId: 4242, files: { "index.html": "a", ...nodePages(4_500) } });
    await deploy(CFG, s.deps, clock);
    s.github.status[`${SHA1}...${SHA2}`] = "ahead";
    s.github.publish({ sha: SHA2, runId: 4243, files: { "index.html": "b" } });
    s.store.calls = [];
    // Calls start at 0, 200 and 400 s; at 600 s the budget is spent.
    expect(await deploy(CFG, s.deps, clock)).toMatchObject({ outcome: "deployed", deleted: 3_000, carried_deletes: 1_500 });
    expect(s.store.calls).toHaveLength(3);
    expect((await readState(s.store)).files.size).toBe(1 + 1_500);
  });

  it("carries keys S3 reports an error for instead of failing the run", async () => {
    const s = setup();
    s.github.publish({ sha: SHA1, runId: 4242, files: { "index.html": "a", "gone/index.html": "g", "kept-error.html": "e" } });
    await deploy(CFG, s.deps, now);
    const hash = (await readState(s.store)).files.get("kept-error.html");
    s.store.refuse.add("site/kept-error.html");
    s.github.status[`${SHA1}...${SHA2}`] = "ahead";
    s.github.publish({ sha: SHA2, runId: 4243, files: { "index.html": "b" } });
    expect(await deploy(CFG, s.deps, now)).toMatchObject({ outcome: "deployed", sha: SHA2, deleted: 1, carried_deletes: 1 });
    expect(s.logs.find((l) => l.msg === "delete-failed")?.fields).toMatchObject({ keys: 1, reason: "refused 1" });
    expect((await readState(s.store)).files.get("kept-error.html")).toBe(hash);
    expect(s.invalidations.at(-1)).not.toContain("/kept-error.html");

    s.store.refuse.clear();
    s.github.status[`${SHA2}...${SHA3}`] = "ahead";
    s.github.publish({ sha: SHA3, runId: 4244, files: { "index.html": "c" } });
    expect(await deploy(CFG, s.deps, now)).toMatchObject({ outcome: "deployed", deleted: 1 });
    expect(s.store.siteKeys()).toEqual(["site/index.html"]);
    expect(s.invalidations.at(-1)).toContain("/kept-error.html");
  });

  it("reads a state written before the cap existed, and leaves carried keys alone when the build is already deployed", async () => {
    const s = setup();
    // The state the old deployer wrote: the deployed build's files, nothing else.
    const pages = nodePages(30);
    const files = new Map(Object.entries({ "index.html": "a", ...pages }).map(([p, body]) => [p, createHash("sha256").update(body).digest("hex")]));
    for (const p of files.keys()) s.store.objects.set(`site/${p}`, { body: Buffer.from("x"), etag: "o" });
    s.store.objects.set(STATE, { body: await encodeDeployStateNdjsonGz({ sha: SHA1, run_id: 4242, digest: "ab".repeat(32), deployed_at: T0.toISOString(), files }), etag: "s1" });

    s.github.status[`${SHA1}...${SHA2}`] = "ahead";
    s.github.publish({ sha: SHA2, runId: 4243, files: { "index.html": "a" } });
    const cfg = { ...CFG, maxDeletesPerRun: 20 };
    expect(await deploy(cfg, s.deps, now)).toMatchObject({ outcome: "deployed", uploaded: 0, deleted: 20, carried_deletes: 10 });

    // Same build again: the run stops before downloading anything, so the 10 carried keys wait for the next build.
    s.store.calls = [];
    expect(await deploy(cfg, s.deps, now)).toEqual({ outcome: "up-to-date", sha: SHA2 });
    expect(s.store.calls).toEqual([]);
    expect(s.store.siteKeys().filter((k) => k.startsWith("site/node/"))).toHaveLength(10);

    s.github.status[`${SHA2}...${SHA3}`] = "ahead";
    s.github.publish({ sha: SHA3, runId: 4244, files: { "index.html": "b" } });
    expect(await deploy(cfg, s.deps, now)).toMatchObject({ outcome: "deployed", deleted: 10 });
    expect(s.store.siteKeys()).toEqual(["site/index.html"]);
  });

  it("on a cold start records carried keys with a hash that forces an upload if the path comes back", async () => {
    const s = setup();
    s.store.objects.set("site/orphan-a.html", { body: Buffer.from("old a"), etag: "o1" });
    s.store.objects.set("site/orphan-b.html", { body: Buffer.from("old b"), etag: "o2" });
    s.github.publish({ sha: SHA1, runId: 4242, files: { "index.html": "a" } });
    expect(await deploy({ ...CFG, maxDeletesPerRun: 1 }, s.deps, now)).toMatchObject({ deleted: 1, carried_deletes: 1 });
    const carried = s.store.siteKeys().find((k) => k.startsWith("site/orphan-"))!.slice("site/".length);
    expect((await readState(s.store)).files.get(carried)).toBe(UNKNOWN_CONTENT_HASH);

    // The carried path is in the next build: it is uploaded, not assumed to be there already.
    s.github.status[`${SHA1}...${SHA2}`] = "ahead";
    s.github.publish({ sha: SHA2, runId: 4243, files: { "index.html": "a", [carried]: "new" } });
    expect(await deploy(CFG, s.deps, now)).toMatchObject({ outcome: "deployed", uploaded: 1, deleted: 0 });
    expect(Buffer.from(s.store.objects.get(`site/${carried}`)!.body).toString()).toBe("new");
  });

  it("keeps an expired retired asset retired when it is carried", async () => {
    const s = setup();
    s.github.publish({ sha: SHA1, runId: 4242, files: { "index.html": "a", "_astro/Base.AAA.css": "a{}" } });
    await deploy(CFG, s.deps, () => T0);
    const t1 = new Date(T0.getTime() + 60 * MIN);
    s.github.status[`${SHA1}...${SHA2}`] = "ahead";
    s.github.publish({ sha: SHA2, runId: 4243, files: { "index.html": "b", "_astro/Base.BBB.css": "b{}" } });
    await deploy(CFG, s.deps, () => t1);
    const t2 = new Date(t1.getTime() + 8 * 24 * 60 * MIN);
    s.github.status[`${SHA2}...${SHA3}`] = "ahead";
    s.github.publish({ sha: SHA3, runId: 4244, files: { "index.html": "c", "_astro/Base.BBB.css": "b{}" } });
    expect(await deploy({ ...CFG, maxDeletesPerRun: 0 }, s.deps, () => t2)).toMatchObject({ deleted: 0, carried_deletes: 1 });
    const st = await readState(s.store);
    expect(st.retired_assets?.get("_astro/Base.AAA.css")).toBe(t1.toISOString());
    expect(st.files.has("_astro/Base.AAA.css")).toBe(false);
    s.github.status[`${SHA3}...${SHA4}`] = "ahead";
    s.github.publish({ sha: SHA4, runId: 4245, files: { "index.html": "d", "_astro/Base.BBB.css": "b{}" } });
    expect(await deploy(CFG, s.deps, () => t2)).toMatchObject({ deleted: 1 });
    expect(s.store.objects.has("site/_astro/Base.AAA.css")).toBe(false);
    expect((await readState(s.store)).retired_assets).toBeUndefined();
  });
});

describe("storePort.delete with S3 per-key errors", () => {
  function s3(errorsFor: (keys: string[]) => { Key?: string; Code?: string }[]) {
    const calls: string[][] = [];
    const store = new S3ObjectStore({
      async send(cmd) {
        const { name, input } = describeCommand(cmd);
        if (name !== "DeleteObjectsCommand") throw new Error(name);
        const keys = (input.Delete as { Objects: { Key: string }[] }).Objects.map((o) => o.Key);
        calls.push(keys);
        const errors = errorsFor(keys);
        return errors.length > 0 ? { Errors: errors } : {};
      },
    });
    return { calls, port: storePort(store, "b") };
  }
  const keys = Array.from({ length: 1_200 }, (_, i) => `site/p-${i}.html`);

  it("reports the keys S3 refused, one call per 1,000 keys, and keeps deleting", async () => {
    const { calls, port } = s3((ks) => (ks.includes("site/p-7.html") ? [{ Key: "site/p-7.html", Code: "InternalError" }] : []));
    expect(await port.delete(keys)).toEqual({ failed: ["site/p-7.html"], reason: "s3: DeleteObjects failed for 1 key(s): site/p-7.html:InternalError" });
    expect(calls.map((c) => c.length)).toEqual([1_000, 200]);
  });

  it("carries the whole call when an error names no key, and returns nothing when all went", async () => {
    const { port } = s3((ks) => (ks.length === 200 ? [{ Code: "InternalError" }] : []));
    expect((await port.delete(keys))?.failed).toEqual(keys.slice(1_000));
    expect(await s3(() => []).port.delete(keys)).toBeUndefined();
  });

  it("still fails the run when a call fails as a whole", async () => {
    const store = new S3ObjectStore({ async send() { throw Object.assign(new Error("SlowDown"), { name: "SlowDown", $metadata: { httpStatusCode: 503 } }); } });
    await expect(storePort(store, "b").delete(keys)).rejects.toThrow("SlowDown");
    await expect(store.deleteBatch("b", ["k"])).rejects.not.toBeInstanceOf(DeleteObjectsKeyError);
  });
});
