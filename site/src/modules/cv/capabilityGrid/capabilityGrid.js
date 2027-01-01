import { LightningElement, api } from "lwc";

export default class CapabilityGrid extends LightningElement {
    static renderMode = "light";

    @api
    get skills() {
        return this._skills;
    }
    set skills(value) {
        this._skills = (value || []).map((skill) => ({
            ...skill,
            line: (skill.keywords || []).join(" · "),
        }));
    }
    _skills = [];
}
