                                                                    
                                                                                        
(() => {
    const header = document.querySelector('.storefront-header');
    if (!header) return;
    const services = document.querySelector('.storefront-services');
    const resize = () => {
        const height = `${Math.ceil(header.getBoundingClientRect().height)}px`;
        document.documentElement.style.setProperty('--rentcar-header-height', height);
        document.body.style.setProperty('--rentcar-header-height', height);
        document.body.style.setProperty('--rentcar-services-height', `${Math.ceil(services?.getBoundingClientRect().height || 0)}px`);
    };
    const sidebar = document.getElementById('storefront-sidebar');
    const toggles = [...document.querySelectorAll('[data-sidebar-toggle]')];
    const backdrop = document.querySelector('.drawer-backdrop');
    let opener;
    const setOpen = open => {
        document.body.classList.toggle('is-sidebar-open', open);
        toggles.forEach(button => button.setAttribute('aria-expanded', String(open)));
        sidebar.inert = !open;
        sidebar.setAttribute('aria-hidden', String(!open));
        if (backdrop) backdrop.hidden = !open;
        if (open) sidebar.querySelector('[data-sidebar-close]')?.focus({ preventScroll: true });
        else opener?.focus({ preventScroll: true });
    };
    if (sidebar) {
        sidebar.inert = true;
        sidebar.setAttribute('aria-hidden', 'true');
        toggles.forEach(button => button.addEventListener('click', () => {
            opener = button;
            setOpen(!document.body.classList.contains('is-sidebar-open'));
        }));
        document.querySelectorAll('[data-sidebar-close]').forEach(button => button.addEventListener('click', () => setOpen(false)));
        document.addEventListener('keydown', event => {
            if (event.key === 'Escape' && document.body.classList.contains('is-sidebar-open')) { setOpen(false); event.preventDefault(); }
        });
    }
    const updateHeader = () => header.classList.toggle('is-scrolled', window.scrollY > 24);
    window.addEventListener('scroll', updateHeader, { passive: true });
    updateHeader();
    const search = document.querySelector('.rentcar-home-light #rental-search');
    if (search) {
        const fitSearch = () => search.closest('.rental-hero').style.setProperty('--home-search-height', `${Math.ceil(search.getBoundingClientRect().height)}px`);
        fitSearch();
        if ('ResizeObserver' in window) new ResizeObserver(fitSearch).observe(search);
        else window.addEventListener('resize', fitSearch);
    }
    resize();
    if ('ResizeObserver' in window) {
        const observer = new ResizeObserver(resize);
        observer.observe(header);
        if (services) observer.observe(services);
    }
    else window.addEventListener('resize', resize);
})();
