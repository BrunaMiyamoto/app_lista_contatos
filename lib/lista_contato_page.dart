import 'package:app_lista_contatos/database_helper.dart';
import 'package:app_lista_contatos/sobre_app_page.dart';
import 'package:flutter/material.dart';

class ListaContatoPage extends StatefulWidget {
  const ListaContatoPage({super.key});

  @override
  State<ListaContatoPage> createState() => _ListaContatoPageState();
}

class _ListaContatoPageState extends State<ListaContatoPage> {
  List<Map<String, dynamic>> contatos = [];

  String? filtroAtual;

  @override
  void initState() {
    super.initState();
    carregarContatos();
  }

  void carregarContatos() async {
    final dados = await DatabaseHelper.buscarContatos(filtro: filtroAtual);
    setState(() {
      contatos = dados;
    });
  }

  void aplicarFiltros(
    String? novoFiltro,
  ) {
    filtroAtual = novoFiltro;
    Navigator.pop(context);
    carregarContatos();
  }

  Future<void> marcarSituacao(int index) async {
    final contato = contatos[index];
    final novoValor = contato["status"] == 1 ? 0 : 1;

    await DatabaseHelper.atualizarContato(
      contato["id"],
      novoValor,
    );
  }

  void adicionarContato() {
    final novoNomeController = TextEditingController();
    final novoContatoController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Novo Contato"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: novoNomeController,
                decoration: InputDecoration(hintText: "Digite o nome..."),
              ),
              SizedBox(
                height: 10,
              ),
              TextField(
                controller: novoContatoController,
                decoration: InputDecoration(hintText: "Digite o numero..."),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                //função para fechar qualquer janela/tela
                Navigator.pop(context);
              },
              child: Text(
                'Cancelar',
              ),
            ),
            TextButton(
              onPressed: () async {
                if (novoNomeController.text.isNotEmpty &&
                    novoContatoController.text.isNotEmpty) {
                  String nomeContato = novoNomeController.text;
                  String sigla = nomeContato.length >= 2
                      ? nomeContato.substring(0, 2).toUpperCase()
                      : nomeContato.toUpperCase();

                  int? numeroConvertido = int.tryParse(
                    novoContatoController.text,
                  );

                  if (numeroConvertido != null) {
                    await DatabaseHelper.inserirContato(
                      sigla,
                      novoNomeController.text,
                      numeroConvertido,
                    );
                    carregarContatos();

                    if (!context.mounted) return;

                    Navigator.pop(context);
                  }
                }
              },
              child: Text(
                'Adicionar',
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Meus Contatos"),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 10, 104, 182),
        foregroundColor: Colors.white,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 10, 104, 182),
              ),
              child: Text(
                "Meus Contatos",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ListTile(
              leading: Icon(Icons.list),
              title: Text("Todos os Contatos"),
              selected: filtroAtual == null,
              onTap: () => aplicarFiltros(null),
            ),
            ListTile(
              leading: Icon(Icons.star),
              title: Text("Favoritos"),
              selected: filtroAtual == "favoritos",
              onTap: () => aplicarFiltros("favoritos"),
            ),

            ListTile(
              leading: Icon(Icons.star_outline),
              title: Text("Não Favoritos"),
              selected: filtroAtual == "nfavoritos",
              onTap: () => aplicarFiltros("nfavoritos"),
            ),
            ListTile(
              leading: Icon(Icons.info_outline),
              title: Text("Sobre o APP"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SobreAppPage(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView.builder(
          // children: [
          itemCount: contatos.length,
          itemBuilder: (context, index) {
            final contato = contatos[index];
            final bool status = contato["status"] == 1;
            return Dismissible(
              direction: DismissDirection.endToStart,
              background: Card(
                color: Colors.red,
                child: Center(
                  child: Text(
                    "Excluir",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ),
              ),
              key: UniqueKey(),
              onDismissed: (direction) async {
                final int contatoId = contato["id"];

                await DatabaseHelper.deletarContato(contatoId);

                carregarContatos();
              },
              child: Card(
                child: ListTile(
                  leading: CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    child: Text(contato["sigla"]),
                  ),

                  title: Text(
                    contato["nome"],
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    contato["numero"].toString(),
                    style: TextStyle(color: Colors.grey),
                  ),
                  trailing: GestureDetector(
                    onTap: () => marcarSituacao(index),
                    child: Icon(
                      Icons.star,
                      color: status ? Colors.amber : Colors.grey,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => adicionarContato(),
        shape: CircleBorder(),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        child: Icon(Icons.add),
      ),
    );
  }
}

// class ListaContatoPage extends StatelessWidget {
//   const ListaContatoPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final List<Map<String, dynamic>> contatos = [
//       {
//         'sigla': 'AS',
//         'nome': 'Ana Souza',
//         'numero': '(14)94719-2929',
//         'status': true,
//       },
//       {
//         'sigla': 'BL',
//         'nome': 'Bruno Lima',
//         'numero': '(14)97499-9889',
//         'status': false,
//       },
//       {
//         'sigla': 'CM',
//         'nome': 'Carla Mendes',
//         'numero': '(14)94999-0009',
//         'status': false,
//       },
//       {
//         'sigla': 'DA',
//         'nome': 'Diego Alves',
//         'numero': '(14)95649-9999',
//         'status': true,
//       },
//       {
//         'sigla': 'ET',
//         'nome': 'Elisa Torres',
//         'numero': '(14)99789-9999',
//         'status': true,
//       },
//     ];
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Meus Contatos"),
//         centerTitle: true,
//         backgroundColor: const Color.fromARGB(255, 10, 104, 182),
//         foregroundColor: Colors.white,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(20),
//         child: ListView.builder(
//           // children: [
//           itemCount: contatos.length,
//           itemBuilder: (context, index) {
//             final contato = contatos[index];
//             final bool status = contato["status"];
//             return Card(
//               child: ListTile(
//                 leading: CircleAvatar(
//                   radius: 30,
//                   backgroundColor: Colors.orange,
//                   foregroundColor: Colors.white,
//                   child: Text(contato["sigla"]),
//                 ),

//                 title: Text(
//                   contato["nome"],
//                   style: TextStyle(
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 subtitle: Text(
//                   contato["numero"],
//                   style: TextStyle(color: Colors.grey),
//                 ),
//                 trailing: Icon(
//                   Icons.star,
//                   color: status ? Colors.amber : Colors.grey,
//                 ),
//               ),
//             );
//           },
//         ),
//       ),

//       floatingActionButton: FloatingActionButton(
//         onPressed: () {},
//         shape: CircleBorder(),
//         backgroundColor: Colors.blue,
//         foregroundColor: Colors.white,
//         child: Icon(Icons.add),
//       ),
//     );
//   }
// }
