// two letter hints for each item on the page based on hint spans in <a> texts

let buffer = "";
const links = document.querySelectorAll("a[data-hint]");
const lists = document.querySelectorAll("ul");

function updateVisualState() {
    links.forEach((link) => {
        const hint = link.dataset.hint.toLowerCase();
        const hintSpans = link.querySelectorAll(".hint");
        const isMatch = buffer.length > 0 && hint.startsWith(buffer);

        // Dim non-matching <li> items when typing has started
        if (buffer.length > 0 && !isMatch) {
            link.parentElement.classList.add("disabled");
        } else {
            link.parentElement.classList.remove("disabled");
        }

        // Toggle .matched on the 1st and/or 2nd <span class="hint">
        hintSpans.forEach((span, index) => {
            if (isMatch && index < buffer.length) {
                span.classList.add("matched");
            } else {
                span.classList.remove("matched");
            }
        });
    });

    lists.forEach((ul) => {
        const header = ul.querySelector("h2");
        if (!header) return;

        const ulLinks = Array.from(ul.querySelectorAll("a[data-hint]"));
        const hasAnyMatch = ulLinks.some((link) =>
            link.dataset.hint.toLowerCase().startsWith(buffer)
        );

        if (buffer.length > 0 && !hasAnyMatch) {
            header.classList.add("disabled");
        } else {
            header.classList.remove("disabled");
        }
    });

}

document.addEventListener("keydown", (event) => {
    if (event.ctrlKey || event.altKey || event.metaKey) {
        return;
    }

    if (event.key === "Escape" || event.target.matches("input")) {
        buffer = "";
        updateVisualState();
        return;
    }

    if (!/^[a-z]$/i.test(event.key)) return;

    buffer += event.key.toLowerCase();

    const exactMatch = Array.from(links).find(
        (link) => link.dataset.hint.toLowerCase() === buffer
    );

    if (exactMatch) {
        window.open(exactMatch.href, "_blank");
    }

    if (buffer.length >= 2) {
        buffer = "";
    }

    updateVisualState();
});
