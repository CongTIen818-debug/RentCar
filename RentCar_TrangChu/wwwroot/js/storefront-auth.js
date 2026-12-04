(() => {
    document.querySelectorAll('[data-password-toggle]').forEach(button => {
        const field = document.getElementById(button.getAttribute('aria-controls'));
        if (!field) return;
        button.addEventListener('click', () => {
            const show = field.type === 'password';
            field.type = show ? 'text' : 'password';
            button.setAttribute('aria-pressed', String(show));
            button.setAttribute('aria-label', show ? 'Ẩn mật khẩu' : 'Hiện mật khẩu');
            if (!button.querySelector('svg')) button.textContent = show ? 'Ẩn' : 'Hiện';
        });
    });
})();
