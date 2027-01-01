import { LightningElement, api } from "lwc";

export default class HeroPanel extends LightningElement {
    static renderMode = "light";

    @api hero = {};
    @api label;
}
