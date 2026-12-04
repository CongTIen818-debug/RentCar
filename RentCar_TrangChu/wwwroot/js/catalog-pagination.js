                                                                                                   
                                                                                                  
                                                                                                     
(() => {
    const results = document.querySelector('[data-catalog-results]');
    if (!results) return;
    const feedback = document.querySelector('[data-catalog-feedback]');
    let pending;
    const catalogPath = location.pathname;
    history.replaceState({ ...history.state, rentCarCatalog: true }, '', location.href);

    async function loadPage(url, pushHistory) {
                                                                                           
        pending?.abort();
        const request = new AbortController();
        pending = request;
        results.setAttribute('aria-busy', 'true');
        feedback.textContent = 'Đang tải danh sách xe…';
        try {
            const response = await fetch(url, {
                headers: { 'X-RentCar-Catalog': '1' }, signal: request.signal
            });
            if (!response.ok || response.redirected) throw new Error('catalog');
            const html = await response.text();
            if (request.signal.aborted) return;
            const template = document.createElement('template');
            template.innerHTML = html;
            if (!template.content.querySelector('.showroom-grid')) throw new Error('catalog');
            results.replaceChildren(template.content);
            if (pushHistory) history.pushState({ rentCarCatalog: true }, '', url);
            feedback.textContent = results.querySelector('.requests-pagination span')?.textContent || 'Đã tải danh sách xe.';
            const header = document.querySelector('.storefront-header');
            const scrollTarget = document.querySelector('.catalog-toolbar') || results;
            const top = scrollTarget.getBoundingClientRect().top + window.scrollY - (header?.getBoundingClientRect().height || 0) - 20;
            results.focus({ preventScroll: true });
            window.scrollTo({ top: Math.max(0, top), behavior: 'instant' });
        } catch (error) {
            if (error.name !== 'AbortError') feedback.textContent = 'Chưa tải được danh sách xe. Vui lòng bấm lại Trang trước hoặc Trang sau.';
        } finally {
            if (pending === request) {
                results.removeAttribute('aria-busy');
                pending = null;
            }
        }
    }

    document.addEventListener('click', event => {
        const link = event.target.closest('[data-catalog-results] .requests-pagination a');
        if (!link || event.defaultPrevented || event.button !== 0 || event.ctrlKey || event.metaKey || event.shiftKey || event.altKey || link.target === '_blank') return;
        const url = new URL(link.href);
        if (url.origin !== location.origin || url.pathname !== catalogPath) return;
        event.preventDefault();
        loadPage(url.href, true);
    });
    window.addEventListener('popstate', event => {
        if (event.state?.rentCarCatalog && location.pathname === catalogPath) loadPage(location.href, false);
    });
})();
