// [WEBSITE-FOUNDATIONS] Static publishing only; no application state.
import { readFileSync, readdirSync, rmSync } from "node:fs";

export default function (config) {
  // [WEBSITE-DELIVERY] Historical footage cannot advertise hidden checks.
  const film = JSON.parse(readFileSync(new URL("./src/_data/film.json", import.meta.url), "utf8"));
  if (typeof film.currentUI !== "boolean") throw new Error("Film review state must be explicit");
  const retired = new Set([film.source, film.poster, film.captions].map(path => path.split("/").at(-1)));
  rmSync(new URL("./_site", import.meta.url), { recursive: true, force: true });
  for (const asset of readdirSync(new URL("./src/assets", import.meta.url))) {
    if (film.currentUI || !retired.has(asset)) config.addPassthroughCopy(`src/assets/${asset}`);
  }
  config.addCollection("journal", api => api.getFilteredByTag("post").reverse());
  return { dir: { input: "src", output: "_site" }, markdownTemplateEngine: "njk" };
}
