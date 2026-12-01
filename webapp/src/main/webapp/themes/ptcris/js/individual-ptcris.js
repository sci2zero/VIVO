/* $This file is distributed under the terms of the license in LICENSE$ */

/* PTCRIS profile pages: "Copy" button (data-copy = selector of the text to copy) */
document.addEventListener('click', function (e) {
    var button = e.target.closest('.pt-copy');
    if (!button || !navigator.clipboard) {
        return;
    }
    var source = document.querySelector(button.getAttribute('data-copy'));
    if (source) {
        navigator.clipboard.writeText(source.innerText.trim()).then(function () {
            button.classList.add('pt-copied');
            setTimeout(function () { button.classList.remove('pt-copied'); }, 1500);
        });
    }
});
