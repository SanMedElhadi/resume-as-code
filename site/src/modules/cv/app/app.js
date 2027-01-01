import { LightningElement } from "lwc";
import data from "../../../../../build/site.data.json";

/**
 * Root component.
 *
 * The data file is produced by `scripts/merge.py --variant site`: resume.json
 * for the facts, variants/site.json for the things a CV schema does not model
 * (hero copy, case-study narrative, writing, download links). Nothing is
 * duplicated between them, so the site cannot drift from the PDFs.
 */
export default class App extends LightningElement {
    static renderMode = "light";

    site = data.x_site || {};
    skills = data.skills || [];
    certificates = data.certificates || [];

    get name() {
        return data.basics?.name;
    }
    get label() {
        return data.basics?.label;
    }
    get profiles() {
        return data.basics?.profiles || [];
    }
    /** Drop nav entries whose section is not rendered, so no link is dead. */
    get nav() {
        const hidden = this.hasWriting ? [] : ["#writing"];
        return (this.site.nav || []).filter((item) => !hidden.includes(item.href));
    }

    /**
     * A stat may name a collection instead of a literal value, so a figure
     * like the certification count is counted from resume.json rather than
     * typed into variants/site.json where it would quietly go stale.
     */
    get hero() {
        const hero = this.site.hero || {};
        const counts = {
            certificates: this.certificates.length,
            skills: this.skills.length,
            caseStudies: this.caseStudies.length,
        };
        return {
            ...hero,
            stats: (hero.stats || []).map((stat) =>
                stat.countOf ? { ...stat, value: String(counts[stat.countOf] ?? "") } : stat,
            ),
        };
    }
    get caseStudies() {
        return this.site.caseStudies || [];
    }
    get writing() {
        return this.site.writing || [];
    }
    get hasWriting() {
        return this.writing.length > 0;
    }
    get cv() {
        return this.site.cv || {};
    }
    get colophon() {
        return this.site.colophon;
    }
}
