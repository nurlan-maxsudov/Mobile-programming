import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/add_product_cubit.dart';
import '../data/product_api.dart';

class AddProductScreen extends StatelessWidget {
  const AddProductScreen({super.key});
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => AddProductCubit(context.read<ProductApi>()),
    child: const _AddProductForm(),
  );
}

class _AddProductForm extends StatefulWidget {
  const _AddProductForm();
  @override
  State<_AddProductForm> createState() => _AddProductFormState();
}

class _AddProductFormState extends State<_AddProductForm> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _price = TextEditingController();
  final _description = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _price.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Add product')),
    body: BlocBuilder<AddProductCubit, AddProductState>(
      builder: (context, state) {
        final saving = state is AddProductSaving;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: state is AddProductSuccess
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check_circle_outline, size: 48),
                    const SizedBox(height: 16),
                    Text(
                      'Product submitted',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    Text(state.product.title),
                    Text('ID: ${state.product.id}'),
                    Text('\$${state.product.price.toStringAsFixed(2)}'),
                    Text(state.product.description),
                    const SizedBox(height: 16),
                    const Text(
                      'This is a demo save. DummyJSON returned this product but did not store it, so it will not appear in the catalog.',
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Back to products'),
                    ),
                  ],
                )
              : Form(
                  key: _form,
                  child: Column(
                    children: [
                      const Text(
                        'Demo: the server simulates saving a product. It will not be added to the catalog.',
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _title,
                        enabled: !saving,
                        decoration: const InputDecoration(
                          labelText: 'Title',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Enter a title.'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _price,
                        enabled: !saving,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Price',
                          prefixText: '\$ ',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          final price = double.tryParse(value?.trim() ?? '');
                          return price == null || !price.isFinite || price < 0
                              ? 'Enter a valid price of zero or more.'
                              : null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _description,
                        enabled: !saving,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Enter a description.'
                            : null,
                      ),
                      if (state is AddProductError)
                        Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Text(
                            state.message,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: saving
                            ? null
                            : () {
                                if (!_form.currentState!.validate()) return;
                                context.read<AddProductCubit>().submit(
                                  title: _title.text.trim(),
                                  price: double.parse(_price.text.trim()),
                                  description: _description.text.trim(),
                                );
                              },
                        child: Text(
                          saving
                              ? 'Submitting...'
                              : state is AddProductError
                              ? 'Retry'
                              : 'Submit product',
                        ),
                      ),
                    ],
                  ),
                ),
        );
      },
    ),
  );
}
