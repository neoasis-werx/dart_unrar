// Generates lib/src/unrar_bindings.dart. Run with `dart run tool/ffigen.dart`.
import 'dart:io';

import 'package:ffigen/ffigen.dart';

const _macroPrefixes = ['ERAR_', 'RAR_', 'RHDF_', 'ROADF_', 'ROADOF_'];
const _typedefs = {'UNRARCALLBACK', 'CHANGEVOLPROC', 'PROCESSDATAPROC'};

Future<void> main() async {
  final packageRoot = Platform.script.resolve('../');

  final generator = FfiGenerator(
    input: Input(
      entryPoints: [packageRoot.resolve('third_party/unrar/dll.hpp')],
      // dll.hpp is plain C behind `extern "C"`; parse it as C so wchar_t
      // resolves through stddef.h (ffigen has no mapping for the C++ builtin).
      // C23 is needed because ffigen evaluates macros with `auto`
      // declarations. The Windows types are defined here instead of via _UNIX
      // so that LPARAM stays pointer sized on every platform (it is `long`
      // under _UNIX, which is 32-bit on Windows).
      compilerOptions: [
        '-xc',
        '-std=c2x',
        '-include',
        'stddef.h',
        '-include',
        'stdint.h',
        '-DCALLBACK=',
        '-DPASCAL=',
        '-DLONG=long',
        '-DHANDLE=void*',
        '-DLPARAM=intptr_t',
        '-DUINT=unsigned',
      ],
    ),
    output: Output(
      dart: DartOutput(
        path: packageRoot.resolve('lib/src/unrar_bindings.dart'),
      ),
      // Must match the assetName in hook/build.dart.
      style: const NativeExternalBindings(assetId: 'package:unrar/unrar.dart'),
      commentType: const CommentType(CommentStyle.any, CommentLength.full),
      preamble: '''
// ignore_for_file: always_specify_types
// ignore_for_file: camel_case_types
// ignore_for_file: non_constant_identifier_names
''',
    ),
    // Only the UnRAR API; the forced system includes would otherwise leak in.
    visitors: [
      Visitor(
        func: (node) {
          if (node.originalName.startsWith('RAR')) node.isIncluded = true;
        },
        struct: (node) {
          if (node.originalName.startsWith('RAR')) node.isIncluded = true;
        },
        enumClass: (node) {
          if (node.originalName == 'UNRARCALLBACK_MESSAGES') {
            node.isIncluded = true;
          }
        },
        macroConstant: (node) {
          if (_macroPrefixes.any(node.originalName.startsWith)) {
            node.isIncluded = true;
          }
        },
        typealias: (node) {
          if (_typedefs.contains(node.originalName)) {
            node.isIncluded = TypealiasInclude.always;
          }
        },
      ),
    ],
  );
  await generator.generate();
}
