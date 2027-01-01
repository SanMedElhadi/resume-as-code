import { LightningElement, api } from "lwc";
import { formatDate } from "cv/format";

/** Certifications grouped by issuer family, newest first within each group. */
export default class CredentialStrip extends LightningElement {
    static renderMode = "light";

    @api
    get certificates() {
        return this._certificates;
    }
    set certificates(value) {
        const list = value || [];
        const names = [];
        for (const cert of list) {
            const group = cert.x_group || cert.issuer || "Other";
            if (!names.includes(group)) names.push(group);
        }
        this._groups = names.map((name) => ({
            name,
            items: list
                .filter((c) => (c.x_group || c.issuer || "Other") === name)
                .map((c) => ({ ...c, when: formatDate(c.date) })),
        }));
        this._certificates = list;
    }
    _certificates = [];
    _groups = [];

    get groups() {
        return this._groups;
    }
}
