(() => {
    const results = document.querySelector('[data-catalog-results]');
    if (!results) return;
    const feedback = document.querySelector('[data-catalog-feedback]');
    const catalog = results.closest('.showroom-catalog');
    const searchForm = document.getElementById('rental-search');
    const paths = new Set([location.pathname]);
    if (searchForm) paths.add(new URL(searchForm.action, location.href).pathname);
    const failure = 'Chưa cập nhật được danh sách xe. Vui lòng thử lại.';
    let pending;
    history.replaceState({ ...history.state, rentCarCatalog: true }, '', location.href);

    function sameCatalog(url) {
        return url.origin === location.origin && paths.has(url.pathname);
    }

    function updateHomeState(fragment) {
        const meta = fragment.querySelector('[data-catalog-meta]');
        if (!meta) return;
        const total = meta.dataset.total;
        const isSearch = meta.dataset.isSearch === 'true';
        const title = document.getElementById('showroom-title');
        const count = document.querySelector('[data-catalog-count]');
        if (title) title.textContent = isSearch ? 'Kết quả tìm xe' : 'Cho thuê xe sang & siêu xe';
        if (count) count.textContent = `${total} xe phù hợp`;

        const panel = document.querySelector('[data-catalog-filters]');
        const controls = fragment.querySelector('template[data-catalog-filter-template]');
        const incomingPanel = controls?.content.querySelector('[data-catalog-filters]');
        if (panel && incomingPanel) {
            const expanded = [...panel.querySelectorAll('details')].map(group => group.open);
            panel.replaceChildren(...incomingPanel.childNodes);
            panel.querySelectorAll('details').forEach((group, index) => {
                group.open = group.open || expanded[index] === true;
            });
        }
        for (const id of ['pickupDate', 'pickupTime', 'returnDate', 'returnTime', 'pickupAt', 'returnAt']) {
            const field = document.getElementById(id);
            if (field) { field.value = meta.dataset[id] || ''; field.setCustomValidity(''); }
        }
        const locationSelect = document.getElementById('locationId');
        if (locationSelect) {
            locationSelect.value = meta.dataset.locationId || '';
            locationSelect.dispatchEvent(new Event('change', { bubbles: true }));
        }
        document.body.classList.toggle('rentcar-search-results', isSearch);
        if (isSearch) {
            document.querySelectorAll('.rental-benefits, .rental-services, .home-story').forEach(node => node.remove());
        } else {
            const intro = fragment.querySelector('template[data-catalog-intro-template]');
            const story = fragment.querySelector('template[data-catalog-story-template]');
            if (!document.querySelector('.rental-benefits, .rental-services') && intro) catalog.before(intro.content.cloneNode(true));
            if (!document.querySelector('.home-story') && story) catalog.after(story.content.cloneNode(true));
        }
        fragment.querySelectorAll('template[data-catalog-filter-template], template[data-catalog-intro-template], template[data-catalog-story-template]')
            .forEach(node => node.remove());
    }

    async function loadPage(url, pushHistory) {
        pending?.abort();
        const request = new AbortController();
        pending = request;
        results.setAttribute('aria-busy', 'true');
        if (feedback) feedback.textContent = 'Đang tải danh sách xe…';
        try {
            const response = await fetch(url, {
                headers: { 'X-RentCar-Catalog': '1' }, signal: request.signal
            });
            if (!response.ok || response.redirected) {
                const error = response.headers.get('content-type')?.includes('application/json') ? await response.json() : null;
                throw new Error(error?.message || failure);
            }
            const html = await response.text();
            if (request.signal.aborted) return;
            const template = document.createElement('template');
            template.innerHTML = html;
            if (!template.content.querySelector('.showroom-grid')) throw new Error(failure);
            updateHomeState(template.content);
            results.replaceChildren(template.content);
            if (pushHistory) history.pushState({ rentCarCatalog: true }, '', url);
            if (feedback) feedback.textContent = results.querySelector('.requests-pagination span')?.textContent || 'Đã cập nhật danh sách xe.';
            if (document.body.classList.contains('is-sidebar-open')) document.querySelector('.drawer-heading [data-sidebar-close]')?.click();
            const header = document.querySelector('.storefront-header');
            const scrollTarget = document.querySelector('.catalog-toolbar') || results;
            const top = scrollTarget.getBoundingClientRect().top + window.scrollY - (header?.getBoundingClientRect().height || 0) - 20;
            results.focus({ preventScroll: true });
            window.scrollTo({ top: Math.max(0, top), behavior: 'instant' });
        } catch (error) {
            if (error.name !== 'AbortError' && feedback) feedback.textContent = error instanceof TypeError ? failure : error.message;
        } finally {
            if (pending === request) {
                results.removeAttribute('aria-busy');
                pending = null;
            }
        }
    }

    document.addEventListener('submit', event => {
        if (event.target !== searchForm || !event.submitter?.matches('[data-catalog-apply]') || event.defaultPrevented) return;
        event.preventDefault();
        const url = new URL(searchForm.action, location.href);
        const values = new URLSearchParams(new FormData(searchForm));
        values.set('page', '1');
        url.search = values.toString();
        loadPage(url.href, true);
    });
    document.addEventListener('click', event => {
        const link = event.target.closest('[data-catalog-results] .requests-pagination a, [data-catalog-clear]');
        if (!link || event.defaultPrevented || event.button !== 0 || event.ctrlKey || event.metaKey || event.shiftKey || event.altKey || link.target === '_blank') return;
        const url = new URL(link.href);
        if (!sameCatalog(url)) return;
        event.preventDefault();
        if (link.matches('[data-catalog-clear]') && searchForm) {
            const validation = new SubmitEvent('rental:validate', {
                cancelable: true, submitter: document.querySelector('[data-catalog-apply]')
            });
            if (!searchForm.dispatchEvent(validation)) return;
            const values = new FormData(searchForm);
            url.search = '';
            for (const key of ['pickupAt', 'returnAt', 'locationId']) url.searchParams.set(key, values.get(key) || '');
            url.searchParams.set('page', '1');
        }
        loadPage(url.href, true);
    });
    window.addEventListener('popstate', event => {
        if (event.state?.rentCarCatalog && sameCatalog(new URL(location.href))) loadPage(location.href, false);
    });
})();
