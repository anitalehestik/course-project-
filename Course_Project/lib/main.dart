import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(CurrencyExchangeApp());
}

class CurrencyExchangeApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Currency Exchange',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      home: ExchangeRatePage(),
    );
  }
}

class ExchangeRatePage extends StatefulWidget {
  @override
  _ExchangeRatePageState createState() => _ExchangeRatePageState();
}

class _ExchangeRatePageState extends State<ExchangeRatePage> {
  final List<String> currencies = [
    'USD', 'EUR', 'GBP', 'JPY', 'AUD', 'CAD', 'CHF', 'CNY', 'SEK', 'INR'
  ];

  String fromCurrency = 'USD';
  String toCurrency = 'EUR';
  double? exchangeRate;
  bool isLoading = false;
  String amountText = '1.0';
  double? convertedAmount;

  final TextEditingController amountController =
  TextEditingController(text: '1.0');

  Future<void> fetchExchangeRate() async {
    setState(() => isLoading = true);
    final url =
        'https://api.frankfurter.app/latest?from=$fromCurrency&to=$toCurrency';
    try {
      final response = await http.get(Uri.parse(url));
      final data = json.decode(response.body);
      setState(() {
        exchangeRate = data['rates'][toCurrency];
        _recalculate();
        isLoading = false;
      });
    } catch (e) {
      print('Error: $e');
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to fetch exchange rate')),
      );
    }
  }

  void _recalculate() {
    final input = double.tryParse(amountController.text);
    if (input != null && exchangeRate != null) {
      setState(() {
        convertedAmount = input * exchangeRate!;
      });
    } else {
      setState(() {
        convertedAmount = null;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    fetchExchangeRate();
    amountController.addListener(_recalculate);
  }

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  Widget _buildDropdown(String label, String value, Function(String?) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        SizedBox(height: 4),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade400),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              onChanged: onChanged,
              items: currencies.map((String currency) {
                return DropdownMenuItem<String>(
                  value: currency,
                  child: Text(currency),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultCard() {
    if (isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      margin: EdgeInsets.symmetric(vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.indigo.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 3),
          )
        ],
      ),
      child: convertedAmount != null
          ? Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${amountController.text} $fromCurrency',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          SizedBox(height: 8),
          Text(
            '= ${convertedAmount!.toStringAsFixed(4)} $toCurrency',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.indigo),
          ),
        ],
      )
          : Center(child: Text('No data', style: TextStyle(fontSize: 18))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Currency Exchange'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: fetchExchangeRate,
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Dropdowns
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildDropdown("From", fromCurrency, (val) {
                    if (val != null && val != toCurrency) {
                      setState(() => fromCurrency = val);
                      fetchExchangeRate();
                    }
                  }),
                  Icon(Icons.compare_arrows, color: Colors.grey[600]),
                  _buildDropdown("To", toCurrency, (val) {
                    if (val != null && val != fromCurrency) {
                      setState(() => toCurrency = val);
                      fetchExchangeRate();
                    }
                  }),
                ],
              ),
              SizedBox(height: 24),
              // Input
              TextField(
                controller: amountController,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Amount in $fromCurrency',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              _buildResultCard(),
              ElevatedButton.icon(
                onPressed: fetchExchangeRate,
                icon: Icon(Icons.refresh),
                label: Text("Refresh Rate"),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
