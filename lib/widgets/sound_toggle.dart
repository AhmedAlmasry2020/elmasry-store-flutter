// El-Masry Store (Flutter)
// Author: Ahmed El-Masry
// File: lib/widgets/sound_toggle.dart - ambient sound on/off button.
import 'package:material_ui/material_ui.dart';

import '../services/ambient_sound.dart';
import '../theme.dart';

class SoundToggle extends StatelessWidget {
  const SoundToggle({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AmbientSound.instance.on,
      builder: (context, on, _) => TextButton.icon(
        onPressed: AmbientSound.instance.toggle,
        icon: Icon(
          on ? Icons.volume_up : Icons.volume_off,
          size: 18,
          color: on ? AppTheme.gold : Colors.grey,
        ),
        label: Text(
          on ? 'SOUND ON' : 'SOUND OFF',
          style: TextStyle(
            fontSize: 11,
            color: on ? AppTheme.gold : Colors.grey,
          ),
        ),
      ),
    );
  }
}
