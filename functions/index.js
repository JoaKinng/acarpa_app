const { onRequest } = require("firebase-functions/v2/https");
const admin = require("firebase-admin");
const { FieldValue } = require("firebase-admin/firestore");

admin.initializeApp();

const db = admin.firestore();

function sendJson(response, statusCode, data) {
  response.status(statusCode).json(data);
}

exports.productsApi = onRequest(async (request, response) => {
  response.set("Access-Control-Allow-Origin", "*");
  response.set(
    "Access-Control-Allow-Methods",
    "GET, POST, PUT, DELETE, OPTIONS"
  );
  response.set("Access-Control-Allow-Headers", "Content-Type");

  if (request.method === "OPTIONS") {
    response.status(204).send("");
    return;
  }

  try {
    const productId = request.query.id;

    if (request.method === "GET") {
      const snapshot = await db.collection("products").orderBy("name").get();

      const products = snapshot.docs.map((doc) => {
        return {
          id: doc.id,
          ...doc.data(),
        };
      });

      sendJson(response, 200, {
        ok: true,
        products,
      });
      return;
    }

    if (request.method === "POST") {
      const product = request.body;

      if (
        !product.name ||
        !product.description ||
        !product.category ||
        product.price === undefined ||
        product.stock === undefined ||
        !product.imageUrl
      ) {
        sendJson(response, 400, {
          ok: false,
          message: "Faltan campos obligatorios del producto.",
        });
        return;
      }

      const docRef = await db.collection("products").add({
        name: product.name,
        description: product.description,
        category: product.category,
        price: Number(product.price),
        stock: Number(product.stock),
        imageUrl: product.imageUrl,
      });

      sendJson(response, 201, {
        ok: true,
        message: "Producto creado correctamente.",
        id: docRef.id,
      });
      return;
    }

    if (request.method === "PUT") {
      if (!productId) {
        sendJson(response, 400, {
          ok: false,
          message: "Debes enviar el id del producto como query param.",
        });
        return;
      }

      const product = request.body;

      await db.collection("products").doc(productId).update({
        name: product.name,
        description: product.description,
        category: product.category,
        price: Number(product.price),
        stock: Number(product.stock),
        imageUrl: product.imageUrl,
      });

      sendJson(response, 200, {
        ok: true,
        message: "Producto actualizado correctamente.",
      });
      return;
    }

    if (request.method === "DELETE") {
      if (!productId) {
        sendJson(response, 400, {
          ok: false,
          message: "Debes enviar el id del producto como query param.",
        });
        return;
      }

      await db.collection("products").doc(productId).delete();

      sendJson(response, 200, {
        ok: true,
        message: "Producto eliminado correctamente.",
      });
      return;
    }

    sendJson(response, 405, {
      ok: false,
      message: "Método no permitido.",
    });
  } catch (error) {
    sendJson(response, 500, {
      ok: false,
      message: "Error en productsApi.",
      error: error.message,
    });
  }
});

exports.purchaseApi = onRequest(async (request, response) => {
  response.set("Access-Control-Allow-Origin", "*");
  response.set("Access-Control-Allow-Methods", "POST, OPTIONS");
  response.set("Access-Control-Allow-Headers", "Content-Type");

  if (request.method === "OPTIONS") {
    response.status(204).send("");
    return;
  }

  if (request.method !== "POST") {
    sendJson(response, 405, {
      ok: false,
      message: "Método no permitido.",
    });
    return;
  }

  try {
    const { userEmail, items } = request.body;

    if (!userEmail || !Array.isArray(items) || items.length === 0) {
      sendJson(response, 400, {
        ok: false,
        message: "Debes enviar userEmail e items.",
      });
      return;
    }

    let total = 0;
    const batch = db.batch();

    for (const item of items) {
      const productRef = db.collection("products").doc(item.productId);
      const productSnapshot = await productRef.get();

      if (!productSnapshot.exists) {
        sendJson(response, 404, {
          ok: false,
          message: `Producto no encontrado: ${item.productId}`,
        });
        return;
      }

      const productData = productSnapshot.data();
      const currentStock = Number(productData.stock || 0);
      const quantity = Number(item.quantity || 0);

      if (quantity <= 0) {
        sendJson(response, 400, {
          ok: false,
          message: "La cantidad debe ser mayor a cero.",
        });
        return;
      }

      if (currentStock < quantity) {
        sendJson(response, 409, {
          ok: false,
          message: `Stock insuficiente para ${productData.name}.`,
        });
        return;
      }

      const subtotal = Number(productData.price) * quantity;
      total += subtotal;

      batch.update(productRef, {
        stock: currentStock - quantity,
      });
    }

    const purchaseRef = db.collection("purchases").doc();

    batch.set(purchaseRef, {
      userEmail,
      total,
      status: "completed",
      source: "postman-api",
      createdAt: FieldValue.serverTimestamp(),
      message: "Correo de confirmación simulado para evaluación.",
      items,
    });

    await batch.commit();

    sendJson(response, 201, {
      ok: true,
      message: "Compra registrada correctamente.",
      purchaseId: purchaseRef.id,
      total,
    });
  } catch (error) {
    sendJson(response, 500, {
      ok: false,
      message: "Error en purchaseApi.",
      error: error.message,
    });
  }
});