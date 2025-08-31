import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:pdf/widgets.dart' as pw;
import 'dart:typed_data';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'POS Bill Printer',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const PosBillScreen(),
    );
  }
}

class PosBillScreen extends StatelessWidget {
  const PosBillScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('POS Bill'),
        actions: [
          IconButton(
            icon: const Icon(Icons.print),
            onPressed: () async {
              // Generate and print the bill
              final pdf = await generatePdf();
              await Printing.layoutPdf(
                onLayout: (format) => pdf,
              );
            },
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 300, // Approx 75mm in logical pixels
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 0),
                ),
              ],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                // Logo
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: const FlutterLogo(size: 60),
                ),
                
                // Header
                const Column(
                  children: [
                    Text(
                      'Shop Name',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '123 Street Name, City, Country',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Phone: +123 456 789',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Date: 2024-12-29 | Invoice: #12345',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
                
                const Divider(thickness: 2, height: 30),
                
                // Items table
                Table(
                  columnWidths: const {
                    0: FlexColumnWidth(3),
                    1: FlexColumnWidth(1),
                    2: FlexColumnWidth(1.5),
                    3: FlexColumnWidth(1.5),
                  },
                  children: [
                    const TableRow(
                      children: [
                        Padding(
                          padding: EdgeInsets.all(5),
                          child: Text('Item', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        Padding(
                          padding: EdgeInsets.all(5),
                          child: Text('Qty', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        Padding(
                          padding: EdgeInsets.all(5),
                          child: Text('Price', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        Padding(
                          padding: EdgeInsets.all(5),
                          child: Text('Total', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    TableRow(
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                      ),
                      children: const [
                        Padding(
                          padding: EdgeInsets.all(5),
                          child: Text('Item 1'),
                        ),
                        Padding(
                          padding: EdgeInsets.all(5),
                          child: Text('2'),
                        ),
                        Padding(
                          padding: EdgeInsets.all(5),
                          child: Text('50.00'),
                        ),
                        Padding(
                          padding: EdgeInsets.all(5),
                          child: Text('100.00'),
                        ),
                      ],
                    ),
                    const TableRow(
                      children: [
                        Padding(
                          padding: EdgeInsets.all(5),
                          child: Text('Item 2'),
                        ),
                        Padding(
                          padding: EdgeInsets.all(5),
                          child: Text('1'),
                        ),
                        Padding(
                          padding: EdgeInsets.all(5),
                          child: Text('30.00'),
                        ),
                        Padding(
                          padding: EdgeInsets.all(5),
                          child: Text('30.00'),
                        ),
                      ],
                    ),
                    TableRow(
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                      ),
                      children: const [
                        Padding(
                          padding: EdgeInsets.all(5),
                          child: Text('Item 3'),
                        ),
                        Padding(
                          padding: EdgeInsets.all(5),
                          child: Text('3'),
                        ),
                        Padding(
                          padding: EdgeInsets.all(5),
                          child: Text('20.00'),
                        ),
                        Padding(
                          padding: EdgeInsets.all(5),
                          child: Text('60.00'),
                        ),
                      ],
                    ),
                  ],
                ),
                
                const Divider(thickness: 2, height: 30),
                
                // Totals
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Subtotal: 190.00'),
                    SizedBox(height: 5),
                    Text('Tax (10%): 19.00'),
                    SizedBox(height: 5),
                    Text(
                      'Total: 209.00',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
                
                const SizedBox(height: 20),
                
                // Footer
                const Column(
                  children: [
                    Text(
                      'Thank you for shopping with us!',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Powered by Your POS System',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Generate PDF for printing
  Future<Uint8List> generatePdf() async {
    final pdf = pw.Document();
    
    pdf.addPage(
      pw.Page(
        pageFormat: const PdfPageFormat(75 * PdfPageFormat.mm, double.infinity,
            marginAll: 0),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Logo - Fixed the FlutterLogo issue
              pw.Center(
                child: pw.SizedBox(
                  width: 60,
                  height: 60,
                  child: pw.FlutterLogo(),
                ),
              ),
              pw.SizedBox(height: 10),
              
              // Header
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(
                      'Shop Name',
                      style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      '123 Street Name, City, Country',
                      style: pw.TextStyle(fontSize: 12),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Phone: +123 456 789',
                      style: pw.TextStyle(fontSize: 12),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Date: 2024-12-29 | Invoice: #12345',
                      style: pw.TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              
              pw.SizedBox(height: 15),
              pw.Divider(thickness: 2),
              pw.SizedBox(height: 15),
              
              // Items table
              pw.Table(
                columnWidths: {
                  0: const pw.FlexColumnWidth(3),
                  1: const pw.FlexColumnWidth(1),
                  2: const pw.FlexColumnWidth(1.5),
                  3: const pw.FlexColumnWidth(1.5),
                },
                children: [
                  pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('Item', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('Qty', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('Price', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('Total', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      ),
                    ],
                  ),
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(
                      color: PdfColor.fromInt(0xFFF7F7F7),
                    ),
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('Item 1'),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('2'),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('50.00'),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('100.00'),
                      ),
                    ],
                  ),
                  pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('Item 2'),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('1'),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('30.00'),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('30.00'),
                      ),
                    ],
                  ),
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(
                      color: PdfColor.fromInt(0xFFF7F7F7),
                    ),
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('Item 3'),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('3'),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('20.00'),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('60.00'),
                      ),
                    ],
                  ),
                ],
              ),
              
              pw.SizedBox(height: 15),
              pw.Divider(thickness: 2),
              pw.SizedBox(height: 15),
              
              // Totals
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text('Subtotal: 190.00'),
                  pw.SizedBox(height: 5),
                  pw.Text('Tax (10%): 19.00'),
                  pw.SizedBox(height: 5),
                  pw.Text(
                    'Total: 209.00',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
              
              pw.SizedBox(height: 20),
              
              // Footer
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(
                      'Thank you for shopping with us!',
                      style: pw.TextStyle(fontSize: 12),
                    ),
                    pw.SizedBox(height: 5),
                    pw.Text(
                      'Powered by Your POS System',
                      style: pw.TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
    
    return pdf.save();
  }
}