import { createElement } from "lwc";
import App from "cv/app";

document.querySelector("#main").appendChild(createElement("cv-app", { is: App }));
