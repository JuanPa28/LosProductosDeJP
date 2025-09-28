# 📱 Flutter CRUD con DummyJSON

Este proyecto es una aplicación móvil desarrollada en **Flutter** que implementa un CRUD (Crear, Leer, Actualizar y Eliminar) de productos utilizando la API pública **DummyJSON**.

---

## 🚀 Breve explicación de la API seleccionada

La aplicación utiliza como base la API [DummyJSON](https://dummyjson.com), una API gratuita que facilita un conjunto de datos de prueba (mock data) para realizar desarrollos. En sus endpoints, posee operaciones relacionadas con la **productos**, lo que permite presentar un CRUD de manera rápida sin tener que proporcionar un backend propio.

Los principales endpoints que se han utilizado son los siguientes:
- **Listar productos**
  `GET https://dummyjson.com/products`
  Devuelve una lista de productos con su ID, su título, su descripción, su precio y su imagen correspondiente.
- **Detalle de producto**
  `GET https://dummyjson.com/products/{id}`
  Devuelve la información de un producto particular según su `id`.
- **Crear producto**
  `POST https://dummyjson.com/products/add`
  Permite crear un producto de prueba a través de la API, que devuelve el producto creado, aunque los cambios no se aplican en la base de datos del servidor (porque es mock data).
- **Actualizar producto**
  `PATCH https://dummyjson.com/products/{id}`
  Permite actualizar un producto existente; el servidor devuelve el producto actualizado, pero los cambios no se almacenan.
- **Eliminar producto**
  `DELETE https://dummyjson.com/products/{id}`
  Permite eliminar un producto propuesto. La API devuelve un aviso de éxito aunque de nuevo, no tiene ninguna incidencia en el backend real.
---

## 📲 Funcionalidades de la app

- Listar productos desde la API.
- Ver detalle de un producto.
- Crear productos **locales** (guardados en la sesión de la app).
- Editar productos tanto de la API como locales.
- Eliminar productos.

---

## ⚙️ Tecnologías usadas

- [Flutter](https://flutter.dev/) (SDK 3.35.3)
- [Provider](https://pub.dev/packages/provider) para la gestión de estado.
- [HTTP](https://pub.dev/packages/http) para las peticiones a la API.
- API pública [DummyJSON](https://dummyjson.com).

---

## 📌 Nota importante

DummyJSON es una **API a modo de prueba**, por lo que sus operaciones de **crear, editar o borrar** no se almacenan de forma persistente sobre servidor.  
En esta aplicación los productos creados y editados se manejan en **local en memoria**, lo cual permite simular de forma correcta el ciclo completo de un CRUD.
