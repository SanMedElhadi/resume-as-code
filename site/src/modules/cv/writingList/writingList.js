import { LightningElement, api } from "lwc";

export default class WritingList extends LightningElement {
    static renderMode = "light";

    @api posts = [];
}
