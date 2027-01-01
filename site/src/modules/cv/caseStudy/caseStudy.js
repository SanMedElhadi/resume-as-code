import { LightningElement, api } from "lwc";

export default class CaseStudy extends LightningElement {
    static renderMode = "light";

    @api study = {};

    /** "View the code" suits a repository; urlLabel overrides it per study. */
    get linkLabel() {
        return this.study.urlLabel || "View the code";
    }
}
