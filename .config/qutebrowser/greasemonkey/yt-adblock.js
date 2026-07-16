// ==UserScript==
// @name         YouTube Ad Skipper & Feed Cleaner
// @namespace    http://tampermonkey.net/
// @version      1.1
// @description  Mutes & skips YouTube video ads instantly AND purges in-feed/sidebar ads.
// @author       everdro1d
// @match        https://www.youtube.com/*
// @grant        none
// @run-at       document-start
// ==/UserScript==

(function() {
    'use strict';

    // VIDEO AD ACCEL & AUTO SKIP

    const CHECK_INTERVAL = 100; // ms
    const MAX_CHROME_SPEED = 16; // Chromium engines cap playbackRate at 16x

    function accelerateAndSkipAds() {
        const video = document.querySelector('video');
        const adContainer = document.querySelector('.ad-showing, .ad-interrupting');

        if (!video) return;

        if (adContainer) {
            video.muted = true;

            if (isFinite(video.duration) && video.currentTime < video.duration) {
                video.currentTime = video.duration - 0.1;
            }

            if (video.playbackRate < MAX_CHROME_SPEED) {
                video.playbackRate = MAX_CHROME_SPEED;
            }
        }

        const skipButtons = [
            '.ytp-ad-skip-button-modern',
            '.ytp-skip-ad-button',
            'button[aria-label^="Skip ad"]',
            '.ytp-ad-skip-button'
        ];

        for (const selector of skipButtons) {
            const btn = document.querySelector(selector);
            if (btn) {
                btn.click();
            }
        }
    }

    // start looping
    setInterval(accelerateAndSkipAds, CHECK_INTERVAL);


    // COSMETIC FILTERING (FEED REMOVAL)

    const FEED_AD_SELECTORS = [
        'ytd-ad-slot-renderer',                  // Standard home/search feed ad slot
        'ytd-promoted-sparkles-web-renderer',    // Banners at the top of feeds
        'ytd-promoted-video-renderer',           // Sponsored videos in lists
        'ytd-display-ad-renderer',               // Display banners in sidebars
        'ytd-statement-banner-renderer',         // YouTube premium/promo banners
        '#masthead-ad',                          // Giant banner at the absolute top of home
        '#player-ads',                           // Ads next to the player
    ];

    function purgeFeedAds() {
        FEED_AD_SELECTORS.forEach(selector => {
            const elements = document.querySelectorAll(selector);
            elements.forEach(el => {
                const parentSlot = el.closest('ytd-rich-item-renderer, ytd-rich-section-renderer');
                if (parentSlot) {
                    parentSlot.remove();
                } else {
                    el.remove();
                }
            });
        });

        const badges = document.querySelectorAll('span.ytd-badge-supported-renderer');
        badges.forEach(badge => {
            if (badge.textContent.trim().toLowerCase() === 'sponsored') {
                const adItem = badge.closest('ytd-rich-item-renderer, ytd-compact-video-renderer, ytd-video-renderer');
                if (adItem) adItem.remove();
            }
        });

        const gridSlots = document.querySelectorAll('ytd-rich-item-renderer');
        gridSlots.forEach(slot => {
            const contentDiv = slot.querySelector('#content');

            // dead ad ghost cell removal
            if ((contentDiv && !contentDiv.children.length) || !slot.querySelector('a[href^="/watch"]')) {
                slot.remove();
            }
        });

        // YouTube wraps rows in sections and grids. If they contain no visible video assets, flatten them.
        const structuralRows = document.querySelectorAll('ytd-rich-section-renderer, ytd-rich-grid-row');
        structuralRows.forEach(row => {
            const hasVideos = row.querySelector('ytd-rich-item-renderer, ytd-video-renderer, ytd-compact-video-renderer');
            if (!hasVideos) {
                row.style.setProperty('display', 'none', 'important');
                row.style.setProperty('margin', '0', 'important');
                row.style.setProperty('padding', '0', 'important');
                row.style.setProperty('height', '0', 'important');
            }
        });

        const grids = document.querySelectorAll('ytd-rich-grid-renderer, #contents.ytd-rich-grid-renderer');
        grids.forEach(grid => {
            // Force the grid to auto-collapse and recalculate its rows dynamically
            grid.style.setProperty('grid-auto-rows', 'max-content', 'important');
        });
    }

    const observer = new MutationObserver((mutations) => {
        purgeFeedAds();
    });

    // Start watching
    if (document.body) {
        observer.observe(document.body, { childList: true, subtree: true });
    } else {
        window.addEventListener('DOMContentLoaded', () => {
            observer.observe(document.body, { childList: true, subtree: true });
            purgeFeedAds();
        });
    }
})();
