document.addEventListener('DOMContentLoaded', () => {
    const root = document.documentElement;
    const themeToggle = document.querySelector('.theme-toggle');
    const savedTheme = localStorage.getItem('rasi_theme') || localStorage.getItem('rasi-theme');
    const preferredTheme = window.matchMedia?.('(prefers-color-scheme: dark)').matches ? 'dark' : 'light';
    const applyTheme = (theme) => {
        const nextTheme = theme === 'dark' ? 'dark' : 'light';
        root.dataset.theme = nextTheme;
        document.body.dataset.theme = nextTheme;
        localStorage.setItem('rasi_theme', nextTheme);
        if (themeToggle) {
            themeToggle.setAttribute('aria-label', nextTheme === 'dark' ? 'Switch to light mode' : 'Switch to dark mode');
            themeToggle.setAttribute('title', nextTheme === 'dark' ? 'Switch to light mode' : 'Switch to dark mode');
            themeToggle.innerHTML = nextTheme === 'dark' ? '<i class="ri-sun-line"></i>' : '<i class="ri-moon-line"></i>';
        }
    };

    applyTheme(savedTheme || preferredTheme);

    themeToggle?.addEventListener('click', () => {
        applyTheme(root.dataset.theme === 'dark' ? 'light' : 'dark');
    });

    document.querySelector('.sidebar-toggle')?.addEventListener('click', () => {
        document.querySelector('#sidebar')?.classList.toggle('open');
    });

    if (window.RASI_FLASH && window.Swal) {
        Swal.fire({
            icon: window.RASI_FLASH.type,
            text: window.RASI_FLASH.message,
            timer: 2400,
            showConfirmButton: false,
        });
    }

    document.querySelectorAll('form[data-confirm]').forEach((form) => {
        form.addEventListener('submit', (event) => {
            if (!window.Swal) return;
            event.preventDefault();
            Swal.fire({
                icon: 'warning',
                title: form.dataset.confirm || 'Are you sure?',
                showCancelButton: true,
                confirmButtonColor: '#2563eb',
                confirmButtonText: 'Yes, continue',
            }).then((result) => {
                if (result.isConfirmed) form.submit();
            });
        });
    });

    document.querySelectorAll('[data-table-search]').forEach((input) => {
        const table = document.querySelector(input.dataset.tableSearch);
        if (!table) return;
        input.addEventListener('input', () => {
            const term = input.value.toLowerCase();
            table.querySelectorAll('tbody tr').forEach((row) => {
                row.style.display = row.innerText.toLowerCase().includes(term) ? '' : 'none';
            });
        });
    });

    initDashboardCharts();
    initReportChart();
    initOrderForm();
});

function initDashboardCharts() {
    if (!window.Chart || !window.RASI_CHARTS) return;
    const makeChart = (id, type, labels, values, colors) => {
        const canvas = document.getElementById(id);
        if (!canvas) return;
        new Chart(canvas, {
            type,
            data: {
                labels,
                datasets: [{
                    data: values,
                    backgroundColor: colors,
                    borderColor: colors,
                    borderWidth: 2,
                    tension: 0.35,
                    fill: type === 'line',
                }],
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                layout: {
                    padding: { top: 4, right: 8, left: 0, bottom: 0 },
                },
                plugins: {
                    legend: {
                        display: type !== 'line',
                        position: 'bottom',
                        labels: {
                            boxWidth: 10,
                            padding: 10,
                        },
                    },
                },
                scales: {
                    x: {
                        ticks: {
                            maxRotation: 0,
                            autoSkip: true,
                        },
                        grid: {
                            display: false,
                        },
                    },
                    y: {
                        beginAtZero: true,
                        ticks: {
                            maxTicksLimit: 4,
                        },
                        grid: {
                            color: 'rgba(148, 163, 184, 0.16)',
                        },
                    },
                },
            },
        });
    };

    makeChart('salesChart', 'line', window.RASI_CHARTS.sales.labels, window.RASI_CHARTS.sales.values, ['#2563eb']);
    makeChart('statusChart', 'doughnut', window.RASI_CHARTS.statuses.labels, window.RASI_CHARTS.statuses.values, ['#f59e0b', '#2563eb', '#64748b', '#16a34a', '#dc2626']);
    makeChart('inventoryChart', 'bar', window.RASI_CHARTS.inventory.labels, window.RASI_CHARTS.inventory.values, ['#16a34a', '#f59e0b', '#dc2626']);
}

function initReportChart() {
    if (!window.Chart || !window.RASI_REPORT_CHART) return;
    const canvas = document.getElementById('reportChart');
    if (!canvas) return;
    new Chart(canvas, {
        type: 'bar',
        data: {
            labels: window.RASI_REPORT_CHART.labels,
            datasets: [{
                label: 'Report values',
                data: window.RASI_REPORT_CHART.values,
                backgroundColor: '#2563eb',
            }],
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            layout: {
                padding: { top: 4, right: 8, left: 0, bottom: 0 },
            },
            plugins: {
                legend: {
                    position: 'bottom',
                    labels: {
                        boxWidth: 10,
                        padding: 10,
                    },
                },
            },
            scales: {
                x: {
                    ticks: {
                        maxRotation: 0,
                        autoSkip: true,
                    },
                    grid: {
                        display: false,
                    },
                },
                y: {
                    beginAtZero: true,
                    ticks: {
                        maxTicksLimit: 4,
                    },
                    grid: {
                        color: 'rgba(148, 163, 184, 0.16)',
                    },
                },
            },
        },
    });
}

function initOrderForm() {
    const wrapper = document.querySelector('[data-order-lines]');
    if (!wrapper) return;

    const template = document.querySelector('#order-line-template');
    const addButton = document.querySelector('[data-add-line]');
    const discountInput = document.querySelector('[data-discount]');
    const deliveryInput = document.querySelector('[data-delivery]');
    const totalNode = document.querySelector('[data-order-total]');
    const grandNode = document.querySelector('[data-order-grand]');

    const bindLine = (line) => {
        const productSelect = line.querySelector('[data-product-select]');
        const quantityInput = line.querySelector('[data-quantity]');
        const priceInput = line.querySelector('[data-price]');
        const subtotalNode = line.querySelector('[data-subtotal]');

        const updateFromProduct = () => {
            const option = productSelect.selectedOptions[0];
            if (option && option.dataset.price && !priceInput.value) {
                priceInput.value = option.dataset.price;
            }
            calculate();
        };

        const calculate = () => {
            const quantity = Number(quantityInput.value || 0);
            const price = Number(priceInput.value || 0);
            subtotalNode.textContent = formatMoney(quantity * price);
            calculateTotals();
        };

        productSelect.addEventListener('change', updateFromProduct);
        quantityInput.addEventListener('input', calculate);
        priceInput.addEventListener('input', calculate);
        line.querySelector('[data-remove-line]')?.addEventListener('click', () => {
            if (wrapper.children.length > 1) {
                line.remove();
                calculateTotals();
            }
        });
        calculate();
    };

    const calculateTotals = () => {
        let total = 0;
        wrapper.querySelectorAll('.order-line').forEach((line) => {
            total += Number(line.querySelector('[data-quantity]')?.value || 0) * Number(line.querySelector('[data-price]')?.value || 0);
        });
        const grand = Math.max(0, total - Number(discountInput?.value || 0) + Number(deliveryInput?.value || 0));
        if (totalNode) totalNode.textContent = formatMoney(total);
        if (grandNode) grandNode.textContent = formatMoney(grand);
    };

    addButton?.addEventListener('click', () => {
        const clone = template.content.firstElementChild.cloneNode(true);
        clone.querySelectorAll('input,select').forEach((field) => field.value = '');
        wrapper.appendChild(clone);
        bindLine(clone);
    });

    discountInput?.addEventListener('input', calculateTotals);
    deliveryInput?.addEventListener('input', calculateTotals);
    wrapper.querySelectorAll('.order-line').forEach(bindLine);
    calculateTotals();
}

function formatMoney(value) {
    return Number(value || 0).toLocaleString(undefined, { minimumFractionDigits: 2, maximumFractionDigits: 2 });
}
