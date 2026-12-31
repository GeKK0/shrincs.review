import { join } from "node:path";
import { expect, it } from "vitest";
import { INFRA, read, stripComments } from "./hcl.ts";

// The API host reads the stylesheet manifest of /node/ pages from the site bucket (rust-api/src/node_ssr.rs, SSR_ASSETS_KEY):
// the egress proxy does not let it reach the site's own name. One object, read only, through the S3 gateway endpoint.
it("lets the API host read the stylesheet manifest of the site, and nothing else of site/", () => {
  const web = stripComments(read(join(INFRA, "modules/web-host/main.tf")));
  const policy = /data "aws_iam_policy_document" "api" \{([\s\S]*?)\n\}/.exec(web)?.[1] ?? "";
  expect(policy).toMatch(/sid\s*=\s*"SsrAssetsRead"\s*\n\s*actions\s*=\s*\["s3:GetObject"\]\s*\n\s*resources\s*=\s*\["\$\{aws_s3_bucket\.site\.arn\}\/site\/data\/ssr-assets\.json"\]/);
  // No other grant on the deployer's prefix: the host never writes the site.
  expect(policy.match(/\/site\//g)?.length).toBe(1);

  // The key the API asks for is the one the site deployer writes (SITE_PREFIX "site/" + data/ssr-assets.json).
  expect(web).toMatch(/SITE_PREFIX\s*=\s*"site\/"/);
  expect(read(join(INFRA, "../rust-api/src/node_ssr.rs"))).toContain('pub const SSR_ASSETS_KEY: &str = "site/data/ssr-assets.json";');
  // And S3 is reached directly: the gateway endpoint admits the site bucket, and NO_PROXY names the regional S3 host.
  expect(stripComments(read(join(INFRA, "envs/prod/main.tf")))).toMatch(/main_vpc_bucket_names\s*=\s*\[local\.buckets\.site,/);
  expect(/\n\s+no_proxy = join\(",", \[([^\]]*)\]/.exec(web)?.[1] ?? "").toContain('".s3.${var.region}.amazonaws.com"');
});
