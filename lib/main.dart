import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const CachoApp());
}

class CachoApp extends StatelessWidget {
  const CachoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simulador de Cacho',
      debugShowCheckedModeBanner: false,
      home: const TableroCacho(),
    );
  }
}

class TableroCacho extends StatefulWidget {
  const TableroCacho({super.key});

  @override
  State<TableroCacho> createState() => _TableroCachoState();
}

class _TableroCachoState extends State<TableroCacho> {
  // Inicialización de los dados en 1
  List<int> dados = [1, 1, 1, 1, 1];
  String resultadoJugada = "Lanza los dados";
  
  // Instanciar Random una sola vez es una mejor práctica de rendimiento
  final Random _random = Random();

  // Función para regenerar aleatoriamente y evaluar
  void lanzarCacho() {
    setState(() {
      dados = List.generate(5, (_) => _random.nextInt(6) + 1);
      resultadoJugada = evaluarJugada(dados);
    });
  }

  // Lógica completa con todas las reglas del Cacho Boliviano
  String evaluarJugada(List<int> dadosActuales) {
    // 1. Conteo de frecuencias
    Map<int, int> conteo = {};
    for (var dado in dadosActuales) {
      conteo[dado] = (conteo[dado] ?? 0) + 1;
    }

    var frecuencias = conteo.values.toList()..sort((a, b) => b.compareTo(a));

    // 2. Lógica para 5 dados iguales
    if (frecuencias[0] == 5) return "GRANDE / DORMIDA";

    // 3. Lógica para 4 dados iguales
    if (frecuencias[0] == 4) return "POKER";

    // 4. Lógica para 3 dados iguales (Full o Trica)
    if (frecuencias[0] == 3) {
      if (frecuencias[1] == 2) return "FULL";
      if (frecuencias[1] == 1) return "TRICA";
    }

    // 5. Lógica para Pares (Doble Par o Par sencillo con denominación)
    if (frecuencias[0] == 2) {
      if (frecuencias[1] == 2) return "DOBLE PAR";
      
      if (frecuencias[1] == 1) {
        // Buscamos qué número específico es el que tiene el par
        int numeroPar = conteo.entries.firstWhere((e) => e.value == 2).key;
        
        switch (numeroPar) {
          case 1: return "BALAS";
          case 2: return "TONTOS";
          case 3: return "TRENES";
          case 4: return "CUADRAS";
          case 5: return "QUINAS";
          case 6: return "SENAS";
          default: return "PAR";
        }
      }
    }

    // 6. Lógica para 5 dados distintos (Escaleras y Nulos)
    if (frecuencias[0] == 1) {
      List<int> dadosOrdenados = List.from(dadosActuales)..sort();
      String secuencia = dadosOrdenados.join('');

      if (secuencia == '12345') return "ESCALERA MENOR";
      if (secuencia == '23456') return "ESCALERA MEDIA";
      if (secuencia == '13456') return "ESCALERA MAYOR"; 
      
      // Si son 5 distintos y no es ninguna escalera, por descarte es nulo
      return "NULO";
    }

    return "Lanza los dados"; 
  }

  // Interfaz de Usuario
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[800], // Fondo verde de tablero
      appBar: AppBar(
        title: const Text('Cacho Boliviano'),
        backgroundColor: Colors.green[900],
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Texto que muestra la jugada obtenida
            Text(
              resultadoJugada,
              style: const TextStyle(
                fontSize: 28, 
                fontWeight: FontWeight.bold, 
                color: Colors.white
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 50),
            // Fila de dados gráficos
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: dados.map((valor) => _construirDado(valor)).toList(),
            ),
            const SizedBox(height: 60),
            // Botón de lanzamiento
            ElevatedButton(
              onPressed: lanzarCacho,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                backgroundColor: Colors.white,
                foregroundColor: Colors.green[900],
                elevation: 5,
                textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)
              ),
              child: const Text("¡LANZAR EL CACHO!"),
            ),
          ],
        ),
      ),
    );
  }

  // Widget para construir el contenedor del dado
  Widget _construirDado(int valor) {
    return Container(
      width: 60,
      height: 60,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.black, width: 2),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Colors.black45,
            offset: Offset(2, 2),
            blurRadius: 4,
          )
        ]
      ),
      child: _dibujarCaraDado(valor),
    );
  }

  // Lógica gráfica para distribuir los puntos del dado
  Widget _dibujarCaraDado(int valor) {
    Widget punto = Container(
      width: 12,
      height: 12,
      decoration: const BoxDecoration(
        color: Colors.black,
        shape: BoxShape.circle,
      ),
    );

    switch (valor) {
      case 1:
        return Stack(children: [
          Align(alignment: Alignment.center, child: punto),
        ]);
      case 2:
        return Stack(children: [
          Align(alignment: Alignment.topLeft, child: punto),
          Align(alignment: Alignment.bottomRight, child: punto),
        ]);
      case 3:
        return Stack(children: [
          Align(alignment: Alignment.topLeft, child: punto),
          Align(alignment: Alignment.center, child: punto),
          Align(alignment: Alignment.bottomRight, child: punto),
        ]);
      case 4:
        return Stack(children: [
          Align(alignment: Alignment.topLeft, child: punto),
          Align(alignment: Alignment.topRight, child: punto),
          Align(alignment: Alignment.bottomLeft, child: punto),
          Align(alignment: Alignment.bottomRight, child: punto),
        ]);
      case 5:
        return Stack(children: [
          Align(alignment: Alignment.topLeft, child: punto),
          Align(alignment: Alignment.topRight, child: punto),
          Align(alignment: Alignment.center, child: punto),
          Align(alignment: Alignment.bottomLeft, child: punto),
          Align(alignment: Alignment.bottomRight, child: punto),
        ]);
      case 6:
        return Stack(children: [
          Align(alignment: Alignment.topLeft, child: punto),
          Align(alignment: Alignment.topRight, child: punto),
          Align(alignment: Alignment.centerLeft, child: punto),
          Align(alignment: Alignment.centerRight, child: punto),
          Align(alignment: Alignment.bottomLeft, child: punto),
          Align(alignment: Alignment.bottomRight, child: punto),
        ]);
      default:
        return Container();
    }
  }
}