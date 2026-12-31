import type { APIRoute, GetStaticPaths } from "astro";
import { publishedLotteryDraws } from "../../../lib/lottery-draws.ts";
import { serializeCanonicalEntrantsJson } from "../../../lib/prizes.ts";

export const getStaticPaths: GetStaticPaths = () => {
  const paths: Array<{ params: { file: string }; props: { body: string } }> = [];
  for (const draw of publishedLotteryDraws()) {
    paths.push({
      params: { file: `week-${draw.week}.json` },
      props: { body: `${JSON.stringify(draw, null, 2)}\n` },
    });
    paths.push({
      params: { file: `week-${draw.week}-entrants.json` },
      props: { body: serializeCanonicalEntrantsJson(draw.entrants) },
    });
  }
  return paths;
};

export const GET: APIRoute = ({ props }) =>
  new Response((props as { body: string }).body, {
    headers: { "content-type": "application/json; charset=utf-8" },
  });
