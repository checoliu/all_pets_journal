import 'package:flutter/material.dart';

import '../../models/pet.dart';

/// 物种分类素材的稳定入口。
///
/// 设计交付只需按约定文件名放入 [assetDirectory]，业务组件无需改动。
/// 当前运行时使用透明 PNG；SVG 设计源文件可保留在设计交付中，但接入 Flutter
/// 需要单独审批 SVG 渲染依赖。
abstract final class PetSpeciesArtworkCatalog {
  static const assetDirectory = 'assets/images/species';

  static String assetPathFor(PetSpecies species) => switch (species) {
    PetSpecies.cat => '$assetDirectory/species_cat.png',
    PetSpecies.dog => '$assetDirectory/species_dog.png',
    PetSpecies.bird => '$assetDirectory/species_bird.png',
    PetSpecies.aquatic => '$assetDirectory/species_aquatic.png',
    PetSpecies.reptile => '$assetDirectory/species_reptile.png',
    PetSpecies.turtle => '$assetDirectory/species_turtle.png',
    PetSpecies.rodent => '$assetDirectory/species_rodent.png',
    PetSpecies.other => '$assetDirectory/species_other.png',
  };
}

/// 用于物种分类信息的可替换素材组件，不用于代表某一只具体宠物。
class PetSpeciesIcon extends StatelessWidget {
  const PetSpeciesIcon({
    required this.species,
    this.size = 24,
    this.color,
    this.semanticLabel,
    super.key,
  });

  final PetSpecies species;
  final double size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final artwork = SizedBox.square(
      dimension: size,
      child: Image.asset(
        PetSpeciesArtworkCatalog.assetPathFor(species),
        width: size,
        height: size,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, _, _) => _NeutralSpeciesFallback(
          species: species,
          color: color ?? IconTheme.of(context).color ?? Colors.black,
        ),
      ),
    );
    final label = semanticLabel;
    return label == null
        ? ExcludeSemantics(child: artwork)
        : Semantics(
            image: true,
            label: label,
            child: ExcludeSemantics(child: artwork),
          );
  }
}

class _NeutralSpeciesFallback extends StatelessWidget {
  const _NeutralSpeciesFallback({required this.species, required this.color});

  final PetSpecies species;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final label = switch (species) {
      PetSpecies.cat => '猫',
      PetSpecies.dog => '狗',
      PetSpecies.bird => '鸟',
      PetSpecies.aquatic => '水',
      PetSpecies.reptile => '爬',
      PetSpecies.turtle => '龟',
      PetSpecies.rodent => '鼠',
      PetSpecies.other => '其',
    };
    return FittedBox(
      key: Key('pet-species-fallback-${species.code}'),
      fit: BoxFit.contain,
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 24,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      ),
    );
  }
}
