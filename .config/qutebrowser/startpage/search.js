// search the page to narrow down results without using hints (don't autofocus)

const searchInput = document.querySelector("#search");
const searchLinks = document.querySelectorAll("a[data-hint]");
const searchLists = document.querySelectorAll("ul");

function filterLinks() {
    const query = searchInput.value.trim().toLowerCase();

    searchLinks.forEach((link) => {
        const text = link.textContent.trim().toLowerCase();
        const isMatch = query === "" || text.startsWith(query);

        if (isMatch) {
            link.parentElement.classList.remove("disabled");
        } else {
            link.parentElement.classList.add("disabled");
        }
    });

    searchLists.forEach((ul) => {
        const header = ul.querySelector("h2");
        if (!header) return;

        const ulLinks = Array.from(ul.querySelectorAll("a[data-hint]"));
        const hasAnyMatch = ulLinks.some((link) =>
            link.textContent.trim().toLowerCase().startsWith(query)
        );

        if (query !== "" && !hasAnyMatch) {
            header.classList.add("disabled");
        } else {
            header.classList.remove("disabled");
        }
    });
}

if (searchInput) {
    searchInput.addEventListener("input", filterLinks);
}
