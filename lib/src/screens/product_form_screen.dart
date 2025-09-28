import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/product_provider.dart';

class ProductFormScreen extends StatefulWidget {
  final Product? product;
  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _priceCtrl;
  late TextEditingController _thumbCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.product?.title ?? "");
    _descCtrl = TextEditingController(text: widget.product?.description ?? "");
    _priceCtrl =
        TextEditingController(text: widget.product?.price.toString() ?? "");
    _thumbCtrl = TextEditingController(text: widget.product?.thumbnail ?? "");
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _thumbCtrl.dispose();
    super.dispose();
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final provider = Provider.of<ProductProvider>(context, listen: false);
    final product = Product(
      id: widget.product?.id ?? 0,
      title: _titleCtrl.text,
      description: _descCtrl.text,
      price: double.tryParse(_priceCtrl.text) ?? 0,
      thumbnail: _thumbCtrl.text,
    );

    if (widget.product == null) {
      // Crear
      final created = await provider.addProduct(product);
      setState(() => _saving = false);
      if (created != null) {
        Navigator.pop(context); // vuelve a la lista
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Producto creado')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${provider.error ?? "Falló"}')),
        );
      }
    } else {
      // Editar
      final updated = await provider.updateProduct(product);
      setState(() => _saving = false);
      if (updated != null) {
        Navigator.pop(context); // vuelve a la pantalla anterior
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Producto actualizado')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${provider.error ?? "Falló"}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.product == null
              ? "Nuevo producto"
              : "Editar producto")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(labelText: "Título"),
                validator: (v) =>
                v == null || v.isEmpty ? "Campo obligatorio" : null,
              ),
              TextFormField(
                controller: _descCtrl,
                decoration: const InputDecoration(labelText: "Descripción"),
              ),
              TextFormField(
                controller: _priceCtrl,
                decoration: const InputDecoration(labelText: "Precio"),
                keyboardType: TextInputType.number,
              ),
              TextFormField(
                controller: _thumbCtrl,
                decoration: const InputDecoration(labelText: "URL de imagen"),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saving ? null : _onSave,
                child: _saving
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Text("Guardar"),
              )
            ],
          ),
        ),
      ),
    );
  }
}
