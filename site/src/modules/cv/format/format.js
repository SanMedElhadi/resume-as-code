/**
 * Date helpers shared by the components.
 *
 * Mirrors the rules in templates/lib.typ so the site and the PDFs describe
 * the same dates the same way: no startDate means an undated entry, and a
 * startDate with no endDate means ongoing.
 */
const MONTHS = ["Jan", "Feb", "Mar", "Apr", "May", "Jun",
                "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];

export function formatDate(value) {
    if (!value) return "";
    if (value.startsWith("TODO")) return value;
    const [year, month] = value.split("-");
    if (month) {
        const index = Number(month);
        if (index >= 1 && index <= 12) return `${MONTHS[index - 1]} ${year}`;
    }
    return year;
}

export function dateRange(start, end) {
    if (!start) return end ? formatDate(end) : "";
    return `${formatDate(start)} – ${end ? formatDate(end) : "Present"}`;
}
