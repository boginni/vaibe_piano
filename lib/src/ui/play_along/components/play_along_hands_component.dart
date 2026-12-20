import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/play_along/play_along_hands_enum.dart';

class PlayAlongHandsComponent extends StatelessWidget {
  const PlayAlongHandsComponent({
    super.key,
    required this.hands,
    required this.onHands,
  });

  final PlayAlongHandsEnum hands;
  final ValueChanged<PlayAlongHandsEnum> onHands;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isLeftHand =
        hands == PlayAlongHandsEnum.left || hands == PlayAlongHandsEnum.both;
    final isRightHand =
        hands == PlayAlongHandsEnum.right || hands == PlayAlongHandsEnum.both;

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        FilterChip(
          label: Text(l10n.left_hand),
          tooltip: l10n.wait_only_on_the_left_hands_notes,
          selected: isLeftHand,
          onSelected: (isOn) =>
              onHands(_handsOf(isLeftHand: isOn, isRightHand: isRightHand)),
        ),
        FilterChip(
          label: Text(l10n.right_hand),
          tooltip: l10n.wait_only_on_the_right_hands_notes,
          selected: isRightHand,
          onSelected: (isOn) =>
              onHands(_handsOf(isLeftHand: isLeftHand, isRightHand: isOn)),
        ),
        FilterChip(
          label: Text(l10n.either_hand),
          tooltip: l10n.go_on_when_one_hand_plays_its_notes,
          selected: !isLeftHand && !isRightHand,
          onSelected: (_) => onHands(PlayAlongHandsEnum.either),
        ),
      ],
    );
  }

  static PlayAlongHandsEnum _handsOf({
    required bool isLeftHand,
    required bool isRightHand,
  }) {
    if (isLeftHand && isRightHand) {
      return PlayAlongHandsEnum.both;
    }

    if (isLeftHand) {
      return PlayAlongHandsEnum.left;
    }

    return isRightHand ? PlayAlongHandsEnum.right : PlayAlongHandsEnum.either;
  }
}
