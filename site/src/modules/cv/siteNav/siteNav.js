import { LightningElement, api } from "lwc";

export default class SiteNav extends LightningElement {
    static renderMode = "light";

    @api name;
    @api items = [];
}
