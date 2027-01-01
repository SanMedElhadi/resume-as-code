// Builds the LWC OSS site into dist/.
//
// The CV content is not duplicated here: resume.json is imported at build
// time, so the site and the PDFs are generated from one file.

import path from "node:path";
import { cp, mkdir, readFile, writeFile } from "node:fs/promises";
import lwc from "@lwc/rollup-plugin";
import resolve from "@rollup/plugin-node-resolve";
import json from "@rollup/plugin-json";
import replace from "@rollup/plugin-replace";

const SLDS = "node_modules/@salesforce-ux/design-system/assets";

// Copy the static shell and the SLDS assets next to the bundle.
const copyStatic = () => ({
  name: "copy-static",
  async writeBundle() {
    await mkdir("dist/assets/styles", { recursive: true });
    await cp("src/index.html", "dist/index.html");
    // This build uses SLDS *design tokens*, not its component classes, so
    // only the :root custom-property blocks are shipped — a few KB instead
    // of the 1.3 MB full stylesheet. (2.264.3 ships icons/images/styles and
    // no fonts directory; the icon sprites alone would cost ~25 MB.)
    const css = await readFile(
      `${SLDS}/styles/salesforce-lightning-design-system.min.css`,
      "utf8",
    );
    const blocks = css.match(/:root\s*\{[^}]*--slds-g-[^}]*\}/g) || [];
    if (blocks.length === 0) {
      this.error("no SLDS token blocks found - did the package layout change?");
    }
    await writeFile(
      "dist/assets/styles/slds-tokens.css",
      "/* SLDS global design tokens, extracted from " +
        "@salesforce-ux/design-system at build time. */\n" +
        blocks.join("\n"),
    );
  },
});

export default {
  input: "src/index.js",
  output: {
    file: "dist/app.js",
    format: "esm",
    sourcemap: false,
  },
  plugins: [
    // The LWC engine branches on process.env.NODE_ENV, which does not exist
    // in a browser: without this the bundle throws before rendering anything.
    replace({
      preventAssignment: true,
      "process.env.NODE_ENV": JSON.stringify("production"),
    }),
    json(),
    // The LWC compiler has no transformer for .json, and rollup runs every
    // plugin's transform hook on every module, so it must be told to skip
    // them and leave resume.json to @rollup/plugin-json.
    lwc({
      exclude: ["**/*.json"],
      modules: [{ dir: path.resolve("src/modules") }],
    }),
    resolve(),
    copyStatic(),
  ],
};
