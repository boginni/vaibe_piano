import 'package:code_assets/code_assets.dart';
import 'package:hooks/hooks.dart';
import 'package:native_toolchain_c/native_toolchain_c.dart';

void main(List<String> args) async {
  await build(args, (input, output) async {
    if (!input.config.buildCodeAssets) {
      return;
    }
    final os = input.config.code.targetOS;
    await CBuilder.library(
      name: 'side_outputs',
      assetName: 'src/side_outputs_bindings.dart',
      sources: ['src/side_outputs.c'],
      includes: ['src'],
      std: os == OS.windows ? null : 'c11',
      defines: {if (os == OS.linux) '_GNU_SOURCE': '1'},
      libraries: [
        if (os == OS.linux) ...['dl', 'pthread', 'm'],
      ],
      frameworks: [
        if (os == OS.macOS) ...['CoreFoundation', 'CoreAudio', 'AudioToolbox'],
      ],
      language: os == OS.macOS ? Language.objectiveC : Language.c,
    ).run(input: input, output: output);
  });
}
