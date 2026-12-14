// Cmd/Ctrl+S saves the current Keystatic entry by clicking its Save/Create
// button (Keystatic has no built-in save shortcut). Capture phase so we beat
// the browser's "Save page as…" dialog.
(function () {
  function findSaveButton() {
    return Array.prototype.find.call(
      document.querySelectorAll('button'),
      function (b) {
        return /^(save|create)$/i.test((b.textContent || '').trim()) && !b.disabled;
      }
    );
  }
  document.addEventListener(
    'keydown',
    function (e) {
      if ((e.metaKey || e.ctrlKey) && !e.altKey && (e.key === 's' || e.key === 'S')) {
        e.preventDefault();
        e.stopPropagation();
        var btn = findSaveButton();
        if (btn) btn.click();
      }
    },
    true
  );
})();
