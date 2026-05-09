// ==UserScript==
// @name        GitHub Image Preview (2026 Update)
// @version     3.0.0
// @description A userscript that adds clickable image thumbnails to GitHub's React file browser
// @license     MIT
// @author      Rob Garrison (Updated by everdro1d - 2026-05-08)
// @namespace   https://github.com/Mottie
// @match       https://github.com/*
// @run-at      document-idle
// @grant       GM_addStyle
// @grant       GM_getValue
// @grant       GM_setValue
// @grant       GM_xmlhttpRequest
// @connect     github.com
// @connect     githubusercontent.com
// @require     https://greasyfork.org/scripts/28721-mutations/code/mutations.js?version=1108163
// @icon        https://github.githubassets.com/pinned-octocat.svg
// ==/UserScript==

(() => {
	"use strict";

    GM_addStyle(`
		/* Modern GitHub React Table overrides */
		.ghip-wrapper.ghip-show-previews table,
		.ghip-wrapper.ghip-show-previews tbody { display: flex !important; flex-wrap: wrap !important; width: 100%; border: none !important; }
		.ghip-wrapper.ghip-show-previews thead { display: none !important; }

		.ghip-wrapper .ghip-content { display:none; }
		.ghip-wrapper.ghip-show-previews .ghip-content { display:flex; width:100%; flex-direction: column; align-items: center; }

		/* Fix: Force rows and custom cells to expand to the image's height */
		.ghip-wrapper.ghip-show-previews tr.react-directory-row { border:0 !important; background-color:transparent !important; height: auto !important; }
		.ghip-preview-cell { height: auto !important; }

		/* Hide default table cells when preview is active */
		.ghip-show-previews tr.react-directory-row:not(.ghsc-header):not(.hidden) > td:not(.ghip-preview-cell) { display:none !important; }

        /* Hide injected cells when not active */
        .ghip-wrapper:not(.ghip-show-previews) .ghip-preview-cell { display: none !important; }

		.ghip-wrapper.ghip-show-previews svg.ghip-non-image,
		.ghip-wrapper.ghip-show-previews img.ghip-non-image { height:80px; width:80px; margin-top:15px; }
		.ghip-wrapper.ghip-show-previews .image { width:100%; position:relative; overflow:hidden; text-align:center; }

		.ghip-wrapper.ghip-tiled tr.react-directory-row:not(.ghsc-header):not(.hidden) {
			width:24.5%; max-width:24.5%; justify-content:center; overflow:hidden;
			display:inline-flex !important; padding:8px !important; height: fit-content !important; }
		.ghip-wrapper.ghip-tiled .image { height:180px; margin:12px !important; }
		.ghip-wrapper.ghip-tiled .image img,
		.ghip-wrapper.ghip-tiled svg { max-height:130px; max-width:90%; object-fit: contain; }

		.ghip-wrapper.ghip-tiled .image:hover img:not(.ghip-non-image) { transform: scale(3); transition: transform 0.2s ease; }

		.ghip-wrapper.ghip-fullw tr.react-directory-row:not(.ghsc-header):not(.hidden) {
			width: 100%; display: flex !important; justify-content: center; padding: 10px !important;
		}

		/* Fix: Allow images in full-width mode to scale to their natural height */
		.ghip-wrapper.ghip-fullw .image { height:auto !important; padding-bottom:0; }
		.ghip-wrapper.ghip-fullw .image img,
		.ghip-wrapper.ghip-fullw svg { max-height: none !important; height: auto !important; }

		.ghip-wrapper .image span { display:block; position:relative; }
		.ghip-wrapper .ghip-folder { margin-bottom:2em; }
		.image .ghip-file-type { font-size:40px; top:-2em; left:0; z-index:2; position:relative; text-shadow:1px 1px 1px #fff, -1px 1px 1px #fff, 1px -1px 1px #fff, -1px -1px 1px #fff; }
		.ghip-wrapper h4 { overflow:hidden; white-space:nowrap; text-overflow:ellipsis; margin:0 12px 5px; font-size: 14px; text-align: center;}

		.ghip-wrapper img, .ghip-wrapper svg { max-width:95%; }
		.ghip-wrapper img.error { border:5px solid red; border-radius:32px; }
		.btn.ghip-tiled > *, .btn.ghip-fullw > *, .ghip-wrapper iframe { pointer-events:none; vertical-align:baseline; }
		.ghip-content span.exploregrid-item .ghip-file-name { cursor:default; }

		.ghip-wrapper img[src*='octocat-spinner'], img[src='/images/spinner.gif'] { width:auto !important; height:auto !important; }
	`);

	const imgExt = /(png|jpg|jpeg|gif|tif|tiff|bmp|webp)$/i;
	const svgExt = /svg$/i;
	const spinner = "https://github.githubassets.com/images/spinners/octocat-spinner-32.gif";

	const folderIconClasses = `
		.octicon-file-directory-fill,
		.octicon-file-directory,
		.octicon-file-symlink-directory,
		.octicon-file-submodule`;

	const tiled = `
		<svg class="octicon" xmlns="http://www.w3.org/2000/svg" width="12" height="12" viewBox="0 0 16 16">
			<path d="M0 0h7v7H0zM9 9h7v7H9zM9 0h7v7H9zM0 9h7v7H0z"/>
		</svg>`;

	const fullWidth = `
		<svg class="octicon" xmlns="http://www.w3.org/2000/svg" width="12" height="12" viewBox="0 0 16 16">
			<path d="M0 0h16v7H0zM0 9h16v7H0z"/>
		</svg>`;

	const imgTemplate = "<a href='${url}' class='exploregrid-item image m-3 js-navigation-open' rel='nofollow'>${content}</a>";
	const spanTemplate = "<span class='exploregrid-item image m-3'>${content}</span>";

	const contentWrap = document.createElement("div");
	contentWrap.className = "ghip-content";

	function setupWraper() {
		const table = $("table[aria-labelledby='folders-and-files']") || $(".react-directory-table");
		if (table && !table.parentElement.classList.contains("ghip-wrapper")) {
			table.parentElement.classList.add("ghip-wrapper");
		}
	}

	function addToggles() {
		if ($(".gh-img-preview") || !$(".ghip-wrapper")) return;

		const div = document.createElement("div");
		const btn = `btn BtnGroup-item tooltipped tooltipped-n" aria-label="Show`;
		div.className = "BtnGroup ml-2 gh-img-preview mb-3";
		div.innerHTML = `
			<button type="button" class="ghip-tiled ${btn} tiled files with image preview">${tiled}</button>
			<button type="button" class="ghip-fullw ${btn} full width files with image preview">${fullWidth}</button>
		`;

		const wrap = $(".ghip-wrapper");
		wrap.parentNode.insertBefore(div, wrap);

		$(".ghip-tiled", div).addEventListener("click", event => openView("tiled", event));
		$(".ghip-fullw", div).addEventListener("click", event => openView("fullw", event));
	}

	function setInitState() {
		const state = GM_getValue("gh-image-preview");
		if (state) openView(state);
	}

	function openView(name, event) {
		setupWraper();
		const wrap = $(".ghip-wrapper");
		if (!wrap) return;

		const el = $(".ghip-" + name);
		if (el && event) {
			el.classList.toggle("selected");
			if (!el.classList.contains("selected")) return showList();
		}
		showPreview(name);
	}

	function showPreview(name) {
		buildPreviews();
		const wrap = $(".ghip-wrapper");
		const selected = "ghip-" + name;
		const notSelected = "ghip-" + (name === "fullw" ? "tiled" : "fullw");

		wrap.classList.add("ghip-show-previews", selected);
		$(".btn." + selected).classList.add("selected");
		wrap.classList.remove(notSelected);
		$(".btn." + notSelected).classList.remove("selected");
		GM_setValue("gh-image-preview", name);
	}

	function showList() {
		const wrap = $(".ghip-wrapper");
		wrap.classList.remove("ghip-show-previews", "ghip-tiled", "ghip-fullw");
		$(".btn.ghip-tiled").classList.remove("selected");
		$(".btn.ghip-fullw").classList.remove("selected");
		GM_setValue("gh-image-preview", "");
	}

	function buildPreviews() {
		const wrap = $(".ghip-wrapper");
		if (!wrap) return;

		$$("tr.react-directory-row", wrap).forEach(row => {
			let content = "";
			const el = $("div.react-directory-filename-column a", row) || $("a.Link--primary", row);
			const url = el ? el.href : "";
			const fileName = el ? el.textContent.trim() : "";
			const title = (type = "file-name") => `<h4 class="ghip-${type}" title="${fileName}">${fileName}</h4>`;

			if (fileName === ".." || (el && el.title && el.title.includes("parent"))) {
				content = url ? updateTemplate(url, "<h4 class='ghip-up-tree'>&middot;&middot;</h4>") : "";
			} else if (imgExt.test(url)) {
				content = updateTemplate(url, `${title()}<img src='${url}?raw=true'/>`);
			} else if (svgExt.test(url)) {
				content = updateTemplate(url, `${title()}${svgPlaceholder(url)}`);
			} else {
				const svg = $("svg.octicon", row);
				if (svg) {
					const noExt = svg.matches(folderIconClasses) ? " ghip-folder" : "";
					const clone = svg.cloneNode(true);
					clone.classList.add("ghip-non-image");

					let inner = `${title("non-image")}<span class="leaflet-tile-container${noExt}">${clone.outerHTML}</span>`;
					content = url ? updateTemplate(url, inner) : updateTemplate(url, inner, spanTemplate);
				}
			}

			// Insert content inside a full-width td to maintain valid HTML table structure
			let td = $(".ghip-preview-cell", row);
			if (!td) {
				td = document.createElement("td");
				td.className = "ghip-preview-cell";
				td.colSpan = 5;
				row.append(td);
			}

			const preview = $(".ghip-content", td) || contentWrap.cloneNode();
			preview.innerHTML = content;
			if (!td.contains(preview)) td.append(preview);
		});
		lazyLoadSVGs();
	}

	function updateTemplate(url, content, template = imgTemplate) {
		return template.replace("${url}", url).replace("${content}", content);
	}

	function svgPlaceholder(url) {
		const str = url.substring(url.lastIndexOf("/") + 1, url.length);
		return `<img data-svg-holder="${str}" data-svg-url="${url}" alt="${str}" src="${spinner}" />`;
	}

	function lazyLoadSVGs() {
		const imgs = $$("[data-svg-holder]");
		if (imgs.length && "IntersectionObserver" in window) {
			let imgObserver = new IntersectionObserver(entries => {
				entries.forEach(entry => {
					if (entry.isIntersecting) {
						const img = entry.target;
						setTimeout(() => {
							const bounds = img.getBoundingClientRect();
							if (bounds.top <= window.innerHeight && bounds.bottom >= 0) {
								getSVG(imgObserver, img);
							}
						}, 300);
					}
				});
			});
			imgs.forEach(img => imgObserver.observe(img));
		}
	}

	function getSVG(observer, img) {
		GM_xmlhttpRequest({
			method: "GET",
			url: img.dataset.svgUrl + "?raw=true",
			onload: response => {
				const url = response.finalUrl,
					file = url.substring(url.lastIndexOf("/") + 1, url.length),
					target = $("[data-svg-holder='" + file + "']"),
					resp = response.responseText,
					abuse = resp.includes("abuse detection");
				if (target && !abuse) {
					const encoded = window.btoa(response.responseText);
					target.src = "data:image/svg+xml;base64," + encoded;
					target.title = "";
					target.classList.remove("error");
					observer.unobserve(img);
				} else if (abuse) {
					img.title = "GitHub is reporting that too many images have been loaded at once, please wait";
					img.classList.add("error");
				}
			}
		});
	}

	function $(selector, el) { return (el || document).querySelector(selector); }
	function $$(selector, el) { return [...(el || document).querySelectorAll(selector)]; }

	function init() {
		if ($(".react-directory-table") || $("table[aria-labelledby='folders-and-files']")) {
			setupWraper();
			addToggles();
			setTimeout(setInitState, 0);
		}
	}

	// Listen for both original event and standard modern page-load events
	document.addEventListener("ghmo:container", init);
	document.addEventListener("turbo:load", init);
	init();
})();
