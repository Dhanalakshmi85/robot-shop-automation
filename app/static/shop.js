const byId = (id, root = document) => root.querySelector(`[data-testid="${id}"]`);
const money = (value) => `€${value.toFixed(2)}`;

async function api(method, path, data) {
  const response = await fetch(`/api${path}`, {
    method,
    headers: {
      "Content-Type": "application/json",
      Authorization: `Bearer ${localStorage.getItem("token") || ""}`,
    },
    body: data && JSON.stringify(data),
  });
  const result = await response.json();
  if (response.status === 401 && path !== "/login") location.replace("/");
  if (!response.ok) throw new Error(result.error);
  return result;
}

function element(tag, { testid, text, className, onClick } = {}) {
  const node = document.createElement(tag);
  if (testid) node.dataset.testid = testid;
  if (text !== undefined) node.textContent = text;
  if (className) node.className = className;
  if (onClick) node.addEventListener("click", onClick);
  return node;
}

function onSubmit(form, action) {
  form.addEventListener("submit", async (event) => {
    event.preventDefault();
    byId("error").textContent = "";
    try {
      await action(Object.fromEntries(new FormData(form)));
    } catch (error) {
      byId("error").textContent = error.message;
    }
  });
}

const showCount = (cart) => { byId("cart-count").textContent = cart.count; };

function startPage() {
  byId("logout").addEventListener("click", () => {
    localStorage.removeItem("token");
    location.href = "/";
  });
}

function startLogin() {
  onSubmit(byId("login-form"), async (data) => {
    localStorage.setItem("token", (await api("POST", "/login", data)).token);
    location.href = "/products";
  });
}

async function startProducts() {
  startPage();
  const list = byId("product-list");
  const load = async () => {
    const products = await api("GET", `/products?sort=${byId("sort").value}`);
    list.replaceChildren(...products.map((product) => {
      const card = element("article", { testid: `product-${product.id}`, className: "card" });
      card.append(
        element("div", { text: product.icon, className: "icon" }),
        element("h3", { testid: "product-name", text: product.name }),
        element("p", { testid: "product-price", text: money(product.price) }),
        element("button", {
          testid: "add",
          text: "Add to cart",
          onClick: async () => showCount(await api("POST", "/cart/items", { product_id: product.id })),
        }),
      );
      return card;
    }));
    list.dataset.sorted = byId("sort").value;
  };
  byId("sort").addEventListener("change", load);
  showCount(await api("GET", "/cart"));
  await load();
}

async function startCart() {
  startPage();
  const show = (cart) => {
    showCount(cart);
    byId("cart-total").textContent = money(cart.total);
    byId("cart-items").replaceChildren(...cart.items.map((item) => {
      const row = element("div", { testid: `cart-item-${item.product_id}`, className: "item" });
      row.append(
        element("span", { text: item.name, className: "name" }),
        element("span", { testid: "quantity", text: `${item.quantity} × ${money(item.price)}` }),
        element("button", {
          testid: "remove",
          text: "Remove",
          onClick: async () => show(await api("DELETE", `/cart/items/${item.product_id}`)),
        }),
      );
      return row;
    }));
  };
  show(await api("GET", "/cart"));
  onSubmit(byId("checkout-form"), async (data) => {
    const order = await api("POST", "/orders", data);
    byId("cart").hidden = true;
    byId("confirmation").hidden = false;
    byId("order-id").textContent = order.id;
    byId("order-total").textContent = money(order.total);
    showCount({ count: 0 });
  });
}
