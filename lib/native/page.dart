import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

const Color _primary = Color(0xFF315B85);
const Color _background = Color(0xFFF7F9FC);

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  String message =
      'Fotografe a capa de um livro para consultar seu título manualmente.';

  bool busy = false;

  Future<void> capture() async {
    if (busy) return;

    setState(() {
      busy = true;
      message = 'Preparando a câmera...';
    });

    XFile? photo;

    try {
      // No navegador, a permissão é gerenciada pelo próprio navegador.
      // Em plataformas nativas, solicitamos a permissão do sistema.
      if (!kIsWeb) {
        final permission = await Permission.camera.request();

        if (!permission.isGranted) {
          if (mounted) {
            setState(() {
              message = permission.isPermanentlyDenied
                  ? 'Acesso à câmera bloqueado. Altere a permissão nas configurações.'
                  : 'Câmera não autorizada. Você pode pesquisar o livro manualmente na aba Livros.';
            });
          }
          return;
        }
      }

      photo = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 1000,
        imageQuality: 80,
      );

      if (!mounted) return;

      if (photo == null) {
        setState(() {
          message = 'Captura cancelada. Você pode tentar novamente.';
        });
        return;
      }

      // A imagem é mantida apenas em memória durante a pré-visualização.
      final bytes = await photo.readAsBytes();

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Prévia da fotografia'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 350,
              maxHeight: 400,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.memory(
                bytes,
                fit: BoxFit.contain,
              ),
            ),
          ),
          actions: [
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _primary,
              ),
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Descartar imagem'),
            ),
          ],
        ),
      );

      if (mounted) {
        setState(() {
          message = 'Imagem descartada. Nenhuma fotografia foi enviada.';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          message =
              'Não foi possível acessar a câmera. Utilize a pesquisa manual na aba Livros.';
        });
      }
    } finally {
      // Em plataformas nativas, tentamos remover o arquivo temporário.
      // No navegador, a imagem é utilizada somente em memória nesta tela.
      if (photo != null && !kIsWeb) {
        try {
          await File(photo.path).delete();
        } catch (_) {
          if (mounted) {
            setState(() {
              message =
                  'Não foi possível excluir o arquivo temporário. Limpe os dados temporários do aplicativo.';
            });
          }
        }
      }

      if (mounted) {
        setState(() {
          busy = false;
        });
      }
    }
  }

  Future<void> openSettings() async {
    if (kIsWeb) {
      setState(() {
        message =
            'Gerencie a permissão da câmera nas configurações de privacidade do navegador.';
      });
      return;
    }

    await openAppSettings();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _background,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
        children: [
          // CABEÇALHO
          const Text(
            'Leitor de capas',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Color(0xFF263445),
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Utilize a câmera para visualizar a capa de um livro.',
            style: TextStyle(
              fontSize: 13,
              color: Colors.black54,
            ),
          ),

          const SizedBox(height: 28),

          // ÍCONE PRINCIPAL
          Center(
            child: Container(
              height: 112,
              width: 112,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF0F7),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Icon(
                Icons.camera_alt_outlined,
                size: 54,
                color: _primary,
              ),
            ),
          ),

          const SizedBox(height: 22),

          const Text(
            'Fotografe uma capa',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w600,
              color: Color(0xFF263445),
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Capture a capa de um livro para visualizar a fotografia. '
            'A identificação do título ainda deverá ser feita pela pesquisa manual.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Colors.black54,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 28),

          // CARTÃO DA CÂMERA
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: const Color(0xFFE8ECF1),
              ),
            ),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 49,
                  child: FilledButton.icon(
                    onPressed: busy ? null : capture,
                    icon: busy
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.camera_alt_outlined),
                    label: Text(
                      busy ? 'Aguarde...' : 'Abrir câmera',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: _primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // MENSAGEM DE ESTADO
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F9FC),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color: _primary,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          message,
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.5,
                            color: Color(0xFF465365),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                TextButton.icon(
                  onPressed: busy ? null : openSettings,
                  icon: const Icon(Icons.settings_outlined),
                  label: const Text('Configurações de permissão'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // PRIVACIDADE
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF0F7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.privacy_tip_outlined,
                  color: _primary,
                  size: 23,
                ),
                SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sua privacidade importa',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF263445),
                          fontSize: 13,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'A fotografia não é enviada para servidores. '
                        'Ela é utilizada apenas na pré-visualização temporária '
                        'e, nas plataformas nativas, o aplicativo tenta excluir '
                        'o arquivo temporário ao finalizar.',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.5,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // ALTERNATIVA MANUAL
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFFE8ECF1),
              ),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.menu_book_outlined,
                  color: _primary,
                  size: 25,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Prefere não utilizar a câmera?',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF263445),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Acesse a aba Livros e pesquise o título manualmente.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
