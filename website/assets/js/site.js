// Rekindle OS website: mobile menu + live download info from GitHub Releases.
(function () {
  var CONFIG = {
    repo: "halvar20000/rekindle-os",
    // SourceForge project page (mirror). Change once the project exists there.
    sourceforge: "https://sourceforge.net/projects/rekindle-os/files/"
  };

  // Mobile menu
  var toggle = document.querySelector(".menu-toggle");
  var nav = document.getElementById("nav");
  if (toggle && nav) {
    toggle.addEventListener("click", function () {
      var open = nav.classList.toggle("open");
      toggle.setAttribute("aria-expanded", open ? "true" : "false");
    });
  }

  // Year in footer
  document.querySelectorAll("[data-year]").forEach(function (el) {
    el.textContent = new Date().getFullYear();
  });

  // Download box(es): elements with [data-release]
  var boxes = document.querySelectorAll("[data-release]");
  if (!boxes.length) return;

  function fmtSize(bytes) {
    return (bytes / 1073741824).toFixed(2).replace(".", ".") + " GB";
  }
  function fmtDate(iso) {
    try { return new Date(iso).toLocaleDateString("en-GB", { year: "numeric", month: "long", day: "numeric" }); }
    catch (e) { return iso.slice(0, 10); }
  }
  function setAll(sel, fn) {
    boxes.forEach(function (b) { b.querySelectorAll(sel).forEach(fn); });
  }

  fetch("https://api.github.com/repos/" + CONFIG.repo + "/releases/latest", { headers: { Accept: "application/vnd.github+json" } })
    .then(function (r) { if (!r.ok) throw new Error("no release"); return r.json(); })
    .then(function (rel) {
      var iso = (rel.assets || []).find(function (a) { return /\.iso$/i.test(a.name); });
      if (!iso) throw new Error("no iso asset");
      var sum = (rel.assets || []).find(function (a) { return /(sha256|SHA256SUMS)/i.test(a.name); });
      var digest = iso.digest && iso.digest.indexOf("sha256:") === 0 ? iso.digest.slice(7) : null;

      boxes.forEach(function (b) { b.classList.add("has-release"); });
      setAll("[data-r-version]", function (el) { el.textContent = rel.name || rel.tag_name; });
      setAll("[data-r-meta]", function (el) {
        el.textContent = iso.name + " · " + fmtSize(iso.size) + " · released " + fmtDate(rel.published_at);
      });
      setAll("[data-r-github]", function (el) {
        el.href = iso.browser_download_url; el.removeAttribute("aria-disabled");
        el.textContent = "Download from GitHub";
      });
      setAll("[data-r-mirror]", function (el) {
        el.href = CONFIG.sourceforge + (rel.tag_name ? rel.tag_name + "/" : "");
        el.removeAttribute("aria-disabled");
      });
      setAll("[data-r-notes]", function (el) { el.href = rel.html_url; el.hidden = false; });
      setAll("[data-r-sumfile]", function (el) {
        if (sum) { el.href = sum.browser_download_url; el.hidden = false; }
      });
      setAll("[data-r-hash]", function (el) {
        if (digest) { el.textContent = "SHA-256: " + digest; el.hidden = false; }
      });
      setAll("[data-r-pending]", function (el) { el.hidden = true; });
    })
    .catch(function () {
      // No public release yet (or API unreachable): keep the "coming soon" state from the HTML.
      setAll("[data-r-pending]", function (el) { el.hidden = false; });
    });
})();
