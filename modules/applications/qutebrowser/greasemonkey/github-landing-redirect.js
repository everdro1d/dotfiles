// ==UserScript==
// @name         GitHub Dashboard (def. landing pg) to Repositories Redirect
// @namespace    Violentmonkey Scripts
// @version      1.0.0
// @description  Redirects GitHub landing page to repository dashboard
// @match        https://github.com/
// @run-at       document-start
// @grant        none
// ==/UserScript==

(function() {
    'use strict';

    const targetUrl = 'https://github.com/everdro1d?tab=repositories&q=&type=&language=&sort='; // or use: 'https://github.com/repos?q=contributed-by%3A%40me+sort%3Aupdated';

    if (window.location.pathname === '/') // still accessible via /dashboard
    {
        window.location.replace(targetUrl);
    }
})();
