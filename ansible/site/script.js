/* ==============================================================================
   FLEXORA - Fashion E-Commerce Interactive Application Logic
   Author: Gautam Kumar | Reg: 12307749
   Features: Cart Drawer, Wishlist, Instant Category Filters (Kids/Men/Women/Acc/Sale), Search, Modals
   ============================================================================== */

document.addEventListener('DOMContentLoaded', () => {
    // -------------------------------------------------------------
    // Application State
    // -------------------------------------------------------------
    let cart = JSON.parse(localStorage.getItem('flexora_cart')) || [];
    let wishlist = JSON.parse(localStorage.getItem('flexora_wishlist')) || [];
    let currentQvProduct = null;
    let qvQuantity = 1;

    // -------------------------------------------------------------
    // DOM Elements
    // -------------------------------------------------------------
    const cartToggle = document.getElementById('cart-toggle');
    const cartDrawer = document.getElementById('cart-drawer');
    const cartOverlay = document.getElementById('cart-overlay');
    const cartClose = document.getElementById('cart-close');
    const cartItemsContainer = document.getElementById('cart-items');
    const cartCountSpan = document.getElementById('cart-count');
    const cartBadge = document.getElementById('cart-badge');
    const cartSubtotal = document.getElementById('cart-subtotal');
    const cartTotal = document.getElementById('cart-total');
    const checkoutBtn = document.getElementById('checkout-btn');

    const wishlistToggle = document.getElementById('wishlist-toggle');
    const wishlistBadge = document.getElementById('wishlist-badge');
    const wishlistDrawer = document.getElementById('wishlist-drawer');
    const wishlistOverlay = document.getElementById('wishlist-overlay');
    const wishlistClose = document.getElementById('wishlist-close');
    const wishlistItemsContainer = document.getElementById('wishlist-items');
    const wishlistCountHeader = document.getElementById('wishlist-count-header');
    const moveAllToCartBtn = document.getElementById('move-all-to-cart-btn');

    const searchToggle = document.getElementById('search-toggle');
    const searchDrawer = document.getElementById('search-drawer');
    const searchInput = document.getElementById('search-input');
    const searchClear = document.getElementById('search-clear');

    const hamburger = document.getElementById('hamburger');
    const navlist = document.getElementById('navlist');

    const quickViewModal = document.getElementById('quick-view-modal');
    const quickViewClose = document.getElementById('quick-view-close');
    const qvImg = document.getElementById('qv-img');
    const qvTitle = document.getElementById('qv-title');
    const qvPrice = document.getElementById('qv-price');
    const qvCategory = document.getElementById('qv-category');
    const qvQty = document.getElementById('qv-qty');
    const qvQtyMinus = document.getElementById('qv-qty-minus');
    const qvQtyPlus = document.getElementById('qv-qty-plus');
    const qvAddToCart = document.getElementById('qv-add-to-cart');

    const checkoutModal = document.getElementById('checkout-modal');
    const checkoutClose = document.getElementById('checkout-close');
    const checkoutForm = document.getElementById('checkout-form');
    const checkoutFormView = document.getElementById('checkout-form-view');
    const checkoutSuccessView = document.getElementById('checkout-success-view');
    const checkoutTotalDisplay = document.getElementById('checkout-total-display');
    const orderIdVal = document.getElementById('order-id-val');
    const successDoneBtn = document.getElementById('success-done-btn');

    const newsletterForm = document.getElementById('newsletter-form');
    const toastContainer = document.getElementById('toast-container');

    const filterFeedback = document.getElementById('filter-feedback');
    const filterFeedbackText = document.getElementById('filter-feedback-text');
    const resetFilterBtn = document.getElementById('reset-filter-btn');

    // -------------------------------------------------------------
    // Toast Notification System
    // -------------------------------------------------------------
    function showToast(message, isSuccess = true) {
        const toast = document.createElement('div');
        toast.className = `toast ${isSuccess ? 'toast-success' : ''}`;
        toast.innerHTML = `
            <i class="fa-solid ${isSuccess ? 'fa-circle-check' : 'fa-circle-exclamation'}"></i>
            <span>${message}</span>
        `;
        toastContainer.appendChild(toast);

        setTimeout(() => {
            toast.style.opacity = '0';
            toast.style.transform = 'translateY(10px)';
            toast.style.transition = 'all 0.3s ease';
            setTimeout(() => toast.remove(), 300);
        }, 3000);
    }

    // -------------------------------------------------------------
    // Shopping Cart Logic
    // -------------------------------------------------------------
    function updateCartUI() {
        const totalItems = cart.reduce((sum, item) => sum + item.quantity, 0);
        const subtotal = cart.reduce((sum, item) => sum + (item.price * item.quantity), 0);

        cartCountSpan.textContent = totalItems;
        cartBadge.textContent = totalItems;
        cartSubtotal.textContent = `$${subtotal.toFixed(2)}`;
        cartTotal.textContent = `$${subtotal.toFixed(2)}`;
        checkoutTotalDisplay.textContent = `$${subtotal.toFixed(2)}`;

        localStorage.setItem('flexora_cart', JSON.stringify(cart));

        if (cart.length === 0) {
            cartItemsContainer.innerHTML = `
                <div class="empty-cart-msg">
                    <i class="fa-solid fa-bag-shopping"></i>
                    <h4>Your shopping bag is empty</h4>
                    <p>Discover our new luxury collection and add your favorite pieces.</p>
                </div>
            `;
            checkoutBtn.disabled = true;
            checkoutBtn.style.opacity = '0.5';
            checkoutBtn.style.cursor = 'not-allowed';
        } else {
            checkoutBtn.disabled = false;
            checkoutBtn.style.opacity = '1';
            checkoutBtn.style.cursor = 'pointer';

            cartItemsContainer.innerHTML = cart.map((item, index) => `
                <div class="cart-item">
                    <img src="${item.img}" alt="${item.title}" class="cart-item-img">
                    <div class="cart-item-info">
                        <div class="cart-item-title">${item.title}</div>
                        <div class="cart-item-price">$${item.price.toFixed(2)}</div>
                        <div class="cart-item-qty">
                            <button class="qty-btn-minus" data-index="${index}">-</button>
                            <span>${item.quantity}</span>
                            <button class="qty-btn-plus" data-index="${index}">+</button>
                        </div>
                    </div>
                    <button class="cart-item-remove" data-index="${index}" title="Remove item">
                        <i class="fa-solid fa-trash-can"></i>
                    </button>
                </div>
            `).join('');
        }
    }

    function addToCart(product, quantity = 1) {
        const existing = cart.find(item => item.id === product.id);
        if (existing) {
            existing.quantity += quantity;
        } else {
            cart.push({
                id: product.id,
                title: product.title,
                price: parseFloat(product.price),
                img: product.img,
                quantity: quantity
            });
        }
        updateCartUI();
        showToast(`Added "${product.title}" to your bag!`);
        openCart();
    }

    function openCart() {
        cartDrawer.classList.add('open');
        cartOverlay.classList.add('open');
    }

    function closeCart() {
        cartDrawer.classList.remove('open');
        cartOverlay.classList.remove('open');
    }

    cartToggle.addEventListener('click', (e) => {
        e.preventDefault();
        openCart();
    });

    cartClose.addEventListener('click', closeCart);
    cartOverlay.addEventListener('click', closeCart);

    cartItemsContainer.addEventListener('click', (e) => {
        const minusBtn = e.target.closest('.qty-btn-minus');
        const plusBtn = e.target.closest('.qty-btn-plus');
        const removeBtn = e.target.closest('.cart-item-remove');

        if (minusBtn) {
            const index = parseInt(minusBtn.dataset.index);
            if (cart[index].quantity > 1) {
                cart[index].quantity--;
            } else {
                const removedTitle = cart[index].title;
                cart.splice(index, 1);
                showToast(`Removed "${removedTitle}"`, false);
            }
            updateCartUI();
        }

        if (plusBtn) {
            const index = parseInt(plusBtn.dataset.index);
            cart[index].quantity++;
            updateCartUI();
        }

        if (removeBtn) {
            const index = parseInt(removeBtn.dataset.index);
            const removedTitle = cart[index].title;
            cart.splice(index, 1);
            showToast(`Removed "${removedTitle}"`, false);
            updateCartUI();
        }
    });

    // -------------------------------------------------------------
    // Wishlist Logic & Dedicated Side Drawer
    // -------------------------------------------------------------
    function renderWishlistDrawer() {
        if (!wishlistItemsContainer) return;

        if (wishlistCountHeader) {
            wishlistCountHeader.textContent = wishlist.length;
        }

        if (wishlist.length === 0) {
            wishlistItemsContainer.innerHTML = `
                <div class="empty-cart-msg">
                    <i class="fa-regular fa-heart"></i>
                    <h4>Your Wishlist is empty</h4>
                    <p>Save items you love by tapping the heart icon on any product.</p>
                </div>
            `;
            if (moveAllToCartBtn) {
                moveAllToCartBtn.disabled = true;
                moveAllToCartBtn.style.opacity = '0.5';
                moveAllToCartBtn.style.cursor = 'not-allowed';
            }
        } else {
            if (moveAllToCartBtn) {
                moveAllToCartBtn.disabled = false;
                moveAllToCartBtn.style.opacity = '1';
                moveAllToCartBtn.style.cursor = 'pointer';
            }

            wishlistItemsContainer.innerHTML = wishlist.map(id => {
                const card = document.querySelector(`.product-card[data-id="${id}"]`);
                if (!card) return '';
                const title = card.dataset.title;
                const price = parseFloat(card.dataset.price).toFixed(2);
                const img = card.dataset.img;
                const origPrice = card.dataset.origPrice;

                return `
                    <div class="cart-item wishlist-item" data-id="${id}">
                        <img src="${img}" alt="${title}" class="cart-item-img">
                        <div class="cart-item-info">
                            <div class="cart-item-title">${title}</div>
                            <div class="cart-item-price">
                                ${origPrice ? `<del style="color: var(--slate-400); font-weight: normal; font-size: 0.8rem; margin-right: 4px;">$${origPrice}</del>` : ''}
                                $${price}
                            </div>
                            <div class="wishlist-item-actions">
                                <button class="wishlist-add-bag-btn" data-id="${id}">
                                    <i class="fa-solid fa-plus"></i> Add to Bag
                                </button>
                            </div>
                        </div>
                        <button class="cart-item-remove wishlist-remove-btn" data-id="${id}" title="Remove from Wishlist">
                            <i class="fa-solid fa-trash-can"></i>
                        </button>
                    </div>
                `;
            }).join('');
        }
    }

    function updateWishlistUI() {
        wishlistBadge.textContent = wishlist.length;
        localStorage.setItem('flexora_wishlist', JSON.stringify(wishlist));

        document.querySelectorAll('.product-card').forEach(card => {
            const id = card.dataset.id;
            const btn = card.querySelector('.wishlist-btn');
            if (btn) {
                if (wishlist.includes(id)) {
                    btn.classList.add('active');
                    btn.innerHTML = '<i class="fa-solid fa-heart"></i>';
                } else {
                    btn.classList.remove('active');
                    btn.innerHTML = '<i class="fa-regular fa-heart"></i>';
                }
            }
        });

        renderWishlistDrawer();
    }

    function toggleWishlist(productId, productTitle) {
        const index = wishlist.indexOf(productId);
        if (index > -1) {
            wishlist.splice(index, 1);
            showToast(`Removed "${productTitle}" from Wishlist`, false);
        } else {
            wishlist.push(productId);
            showToast(`Saved "${productTitle}" to Wishlist! ❤️`);
        }
        updateWishlistUI();
    }

    function openWishlist() {
        closeCart();
        wishlistDrawer.classList.add('open');
        wishlistOverlay.classList.add('open');
        renderWishlistDrawer();
    }

    function closeWishlist() {
        wishlistDrawer.classList.remove('open');
        wishlistOverlay.classList.remove('open');
    }

    wishlistToggle.addEventListener('click', (e) => {
        e.preventDefault();
        openWishlist();
    });

    if (wishlistClose) {
        wishlistClose.addEventListener('click', closeWishlist);
    }

    if (wishlistOverlay) {
        wishlistOverlay.addEventListener('click', closeWishlist);
    }

    // Wishlist Drawer internal events (Move to Bag, Remove item, Move All)
    if (wishlistItemsContainer) {
        wishlistItemsContainer.addEventListener('click', (e) => {
            // Individual item Add to Bag
            const addBagBtn = e.target.closest('.wishlist-add-bag-btn');
            if (addBagBtn) {
                const id = addBagBtn.dataset.id;
                const card = document.querySelector(`.product-card[data-id="${id}"]`);
                if (card) {
                    const product = {
                        id: card.dataset.id,
                        title: card.dataset.title,
                        price: card.dataset.price,
                        img: card.dataset.img
                    };
                    addToCart(product, 1);
                    showToast(`Moved "${product.title}" to Bag! 🛍️`);
                }
            }

            // Individual item Remove from Wishlist
            const removeBtn = e.target.closest('.wishlist-remove-btn');
            if (removeBtn) {
                const id = removeBtn.dataset.id;
                const card = document.querySelector(`.product-card[data-id="${id}"]`);
                const title = card ? card.dataset.title : 'Item';
                const index = wishlist.indexOf(id);
                if (index > -1) {
                    wishlist.splice(index, 1);
                    showToast(`Removed "${title}" from Wishlist`, false);
                    updateWishlistUI();
                }
            }
        });
    }

    if (moveAllToCartBtn) {
        moveAllToCartBtn.addEventListener('click', () => {
            if (wishlist.length === 0) return;
            wishlist.forEach(id => {
                const card = document.querySelector(`.product-card[data-id="${id}"]`);
                if (card) {
                    addToCart({
                        id: card.dataset.id,
                        title: card.dataset.title,
                        price: card.dataset.price,
                        img: card.dataset.img
                    }, 1);
                }
            });
            wishlist = [];
            updateWishlistUI();
            closeWishlist();
            openCart();
            showToast("All wishlist items moved to your Shopping Bag! 🛍️");
        });
    }

    // -------------------------------------------------------------
    // Card Click Events (Delegation)
    // -------------------------------------------------------------
    document.addEventListener('click', (e) => {
        // Add to Cart button
        const addBtn = e.target.closest('.add-to-cart-btn');
        if (addBtn) {
            const card = addBtn.closest('.product-card');
            const product = {
                id: card.dataset.id,
                title: card.dataset.title,
                price: card.dataset.price,
                img: card.dataset.img
            };
            addToCart(product, 1);
        }

        // Wishlist heart
        const wishBtn = e.target.closest('.wishlist-btn');
        if (wishBtn) {
            const card = wishBtn.closest('.product-card');
            toggleWishlist(card.dataset.id, card.dataset.title);
        }

        // Quick View
        const qvBtn = e.target.closest('.quick-view-btn');
        if (qvBtn) {
            const card = qvBtn.closest('.product-card');
            currentQvProduct = {
                id: card.dataset.id,
                title: card.dataset.title,
                price: card.dataset.price,
                img: card.dataset.img,
                category: card.dataset.category
            };
            openQuickView(currentQvProduct);
        }
    });

    // -------------------------------------------------------------
    // Quick View Modal
    // -------------------------------------------------------------
    function openQuickView(product) {
        qvImg.src = product.img;
        qvImg.alt = product.title;
        qvTitle.textContent = product.title;
        qvPrice.textContent = `$${parseFloat(product.price).toFixed(2)}`;
        qvCategory.textContent = product.category ? `${product.category.toUpperCase()} LINE` : 'LUXURY COLLECTION';
        qvQuantity = 1;
        qvQty.textContent = qvQuantity;
        quickViewModal.classList.add('open');
    }

    function closeQuickView() {
        quickViewModal.classList.remove('open');
    }

    quickViewClose.addEventListener('click', closeQuickView);
    quickViewModal.addEventListener('click', (e) => {
        if (e.target === quickViewModal) closeQuickView();
    });

    qvQtyMinus.addEventListener('click', () => {
        if (qvQuantity > 1) {
            qvQuantity--;
            qvQty.textContent = qvQuantity;
        }
    });

    qvQtyPlus.addEventListener('click', () => {
        qvQuantity++;
        qvQty.textContent = qvQuantity;
    });

    qvAddToCart.addEventListener('click', () => {
        if (currentQvProduct) {
            addToCart(currentQvProduct, qvQuantity);
            closeQuickView();
        }
    });

    document.querySelectorAll('.color-dot').forEach(dot => {
        dot.addEventListener('click', function() {
            document.querySelectorAll('.color-dot').forEach(d => d.classList.remove('active'));
            this.classList.add('active');
            showToast(`Selected Color: ${this.dataset.color}`);
        });
    });

    // -------------------------------------------------------------
    // Category Filtering (Kids, Men, Women, Accessories, Sale, All)
    // -------------------------------------------------------------
    const filterTabs = document.querySelectorAll('.tab-btn');
    const allProductCards = document.querySelectorAll('.product-card');

    function applyFilter(category) {
        let matchCount = 0;
        allProductCards.forEach(card => {
            const catList = (card.dataset.category || '').toLowerCase().split(/\s+/);
            if (category === 'all' || catList.includes(category.toLowerCase())) {
                card.style.display = 'flex';
                card.style.animation = 'fadeIn 0.3s ease';
                matchCount++;
            } else {
                card.style.display = 'none';
            }
        });

        if (category === 'all') {
            filterFeedback.style.display = 'none';
        } else {
            filterFeedback.style.display = 'block';
            filterFeedbackText.textContent = `${category.toUpperCase()} (${matchCount} items)`;
        }
    }

    function updateTabCounts() {
        filterTabs.forEach(tab => {
            const cat = tab.dataset.category;
            const countSpan = tab.querySelector('.tab-count');
            if (!countSpan) return;
            if (cat === 'all') {
                countSpan.textContent = `(${allProductCards.length})`;
            } else {
                let cnt = 0;
                allProductCards.forEach(card => {
                    const catList = (card.dataset.category || '').toLowerCase().split(/\s+/);
                    if (catList.includes(cat.toLowerCase())) cnt++;
                });
                countSpan.textContent = `(${cnt})`;
            }
        });
    }
    updateTabCounts();

    filterTabs.forEach(tab => {
        tab.addEventListener('click', function() {
            filterTabs.forEach(t => t.classList.remove('active'));
            this.classList.add('active');
            const category = this.dataset.category;
            applyFilter(category);
        });
    });

    if (resetFilterBtn) {
        resetFilterBtn.addEventListener('click', (e) => {
            e.preventDefault();
            filterTabs.forEach(t => t.classList.remove('active'));
            document.querySelector('.tab-btn[data-category="all"]').classList.add('active');
            applyFilter('all');
        });
    }

    // Category Card click handlers (Department cards above catalog)
    document.querySelectorAll('.category-card').forEach(card => {
        card.addEventListener('click', function() {
            const filter = this.dataset.filter;
            document.getElementById('shop').scrollIntoView({ behavior: 'smooth' });

            filterTabs.forEach(t => {
                if (t.dataset.category === filter) {
                    t.classList.add('active');
                } else {
                    t.classList.remove('active');
                }
            });
            applyFilter(filter);
            showToast(`Filtered for: ${filter.toUpperCase()}`);
        });
    });

    // -------------------------------------------------------------
    // Live Search Functionality
    // -------------------------------------------------------------
    searchToggle.addEventListener('click', (e) => {
        e.preventDefault();
        searchDrawer.classList.toggle('open');
        if (searchDrawer.classList.contains('open')) {
            searchInput.focus();
        }
    });

    searchClear.addEventListener('click', () => {
        searchInput.value = '';
        applyFilter('all');
        searchDrawer.classList.remove('open');
    });

    searchInput.addEventListener('input', (e) => {
        const query = e.target.value.toLowerCase().trim();
        allProductCards.forEach(card => {
            const title = (card.dataset.title || '').toLowerCase();
            const category = (card.dataset.category || '').toLowerCase();
            if (title.includes(query) || category.includes(query)) {
                card.style.display = 'flex';
            } else {
                card.style.display = 'none';
            }
        });
    });

    // Close search/drawers on Esc key
    document.addEventListener('keydown', (e) => {
        if (e.key === 'Escape') {
            searchDrawer.classList.remove('open');
            closeCart();
            closeWishlist();
            closeQuickView();
            checkoutModal.classList.remove('open');
        }
    });

    // -------------------------------------------------------------
    // Checkout Flow
    // -------------------------------------------------------------
    checkoutBtn.addEventListener('click', () => {
        closeCart();
        checkoutFormView.style.display = 'block';
        checkoutSuccessView.style.display = 'none';
        checkoutModal.classList.add('open');
    });

    checkoutClose.addEventListener('click', () => {
        checkoutModal.classList.remove('open');
    });

    checkoutModal.addEventListener('click', (e) => {
        if (e.target === checkoutModal) checkoutModal.classList.remove('open');
    });

    document.querySelectorAll('.pay-radio').forEach(radio => {
        radio.addEventListener('click', function() {
            document.querySelectorAll('.pay-radio').forEach(r => r.classList.remove('active'));
            this.classList.add('active');
        });
    });

    checkoutForm.addEventListener('submit', (e) => {
        e.preventDefault();
        const custName = document.getElementById('cust-name').value;
        const randomOrderId = `#FLX-${Math.floor(10000 + Math.random() * 90000)}`;

        orderIdVal.textContent = randomOrderId;
        checkoutFormView.style.display = 'none';
        checkoutSuccessView.style.display = 'block';

        cart = [];
        updateCartUI();

        showToast(`Thank you ${custName}! Order ${randomOrderId} confirmed! 🎉`);
    });

    successDoneBtn.addEventListener('click', () => {
        checkoutModal.classList.remove('open');
    });

    // -------------------------------------------------------------
    // Newsletter Subscription
    // -------------------------------------------------------------
    newsletterForm.addEventListener('submit', (e) => {
        e.preventDefault();
        const email = document.getElementById('newsletter-email').value;
        showToast(`Thank you! Subscription confirmed for ${email}. Check your inbox for 30% OFF!`);
        newsletterForm.reset();
    });

    // -------------------------------------------------------------
    // Countdown Timer for Promo Strip
    // -------------------------------------------------------------
    const targetDate = new Date();
    targetDate.setDate(targetDate.getDate() + 3);
    targetDate.setHours(targetDate.getHours() + 12);

    function updateCountdown() {
        const now = new Date().getTime();
        const difference = targetDate.getTime() - now;

        if (difference > 0) {
            const days = Math.floor(difference / (1000 * 60 * 60 * 24));
            const hours = Math.floor((difference % (1000 * 60 * 60 * 24)) / (1000 * 60 * 60));
            const minutes = Math.floor((difference % (1000 * 60 * 60)) / (1000 * 60));
            const seconds = Math.floor((difference % (1000 * 60)) / 1000);

            const dEl = document.getElementById('days');
            const hEl = document.getElementById('hours');
            const mEl = document.getElementById('minutes');
            const sEl = document.getElementById('seconds');

            if (dEl) dEl.textContent = String(days).padStart(2, '0');
            if (hEl) hEl.textContent = String(hours).padStart(2, '0');
            if (mEl) mEl.textContent = String(minutes).padStart(2, '0');
            if (sEl) sEl.textContent = String(seconds).padStart(2, '0');
        }
    }
    setInterval(updateCountdown, 1000);
    updateCountdown();

    // -------------------------------------------------------------
    // Mobile Hamburger Navigation
    // -------------------------------------------------------------
    hamburger.addEventListener('click', () => {
        navlist.classList.toggle('open');
        const icon = hamburger.querySelector('i');
        if (navlist.classList.contains('open')) {
            icon.classList.remove('fa-bars');
            icon.classList.add('fa-xmark');
        } else {
            icon.classList.remove('fa-xmark');
            icon.classList.add('fa-bars');
        }
    });

    document.querySelectorAll('.navlist .link').forEach(link => {
        link.addEventListener('click', () => {
            navlist.classList.remove('open');
            const icon = hamburger.querySelector('i');
            if (icon) {
                icon.classList.remove('fa-xmark');
                icon.classList.add('fa-bars');
            }
        });
    });

    // Footer Links
    const footerCart = document.getElementById('footer-cart-link');
    const footerWishlist = document.getElementById('footer-wishlist-link');

    if (footerCart) footerCart.addEventListener('click', (e) => { e.preventDefault(); openCart(); });
    if (footerWishlist) footerWishlist.addEventListener('click', (e) => { e.preventDefault(); openWishlist(); });

    // Initial render
    updateCartUI();
    updateWishlistUI();
});
