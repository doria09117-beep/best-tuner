import 'package:flutter/material.dart';
import 'package:pitch_kit/pitch_kit.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Tuner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6200EE)),
        useMaterial3: true,
      ),
      home: const TunerHomePage(),
    );
  }
}

class TunerHomePage extends StatefulWidget {
  const TunerHomePage({super.key});

  @override
  State<TunerHomePage> createState() => _TunerHomePageState();
}

class _TunerHomePageState extends State<TunerHomePage> {
  InstrumentProfile _selectedProfile = InstrumentProfile.guitar;
  String _noteName = '-';
  double _freq = 0.0;
  int _cents = 0;

  // 內建選項（pitch_kit 預設提供）
  // 特殊調弦與多弦樂器，用自訂 InstrumentProfile 的方式加在這裡
  final List<InstrumentProfile> _profiles = [
    InstrumentProfile.guitar,
    InstrumentProfile.ukulele,
    InstrumentProfile.bass,
    // 以下為自訂範例：Drop D 吉他
    const InstrumentProfile(
      name: 'Guitar (Drop D)',
      minFreq: 60.0,
      maxFreq: 5000.0,
      bassCeiling: 400.0,
      harmonicPivot: 200.0,
      openStrings: [
        OpenString('D2', 73.42),
        OpenString('A2', 110.00),
        OpenString('D3', 146.83),
        OpenString('G3', 196.00),
        OpenString('B3', 246.94),
        OpenString('E4', 329.63),
      ],
    ),
    // 以下為自訂範例：5 弦 Bass（低 B）
    const InstrumentProfile(
      name: 'Bass (5-string)',
      minFreq: 30.0,
      maxFreq: 1500.0,
      bassCeiling: 400.0,
      harmonicPivot: 200.0,
      openStrings: [
        OpenString('B0', 30.87),
        OpenString('E1', 41.20),
        OpenString('A1', 55.00),
        OpenString('D2', 73.42),
        OpenString('G2', 98.00),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tuner'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 樂器選擇下拉選單
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: DropdownButton<InstrumentProfile>(
              isExpanded: true,
              value: _selectedProfile,
              items: _profiles.map((profile) {
                return DropdownMenuItem(
                  value: profile,
                  child: Text(profile.name),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedProfile = value;
                    _noteName = '-';
                    _freq = 0.0;
                    _cents = 0;
                  });
                }
              },
            ),
          ),

          // 調音器主體
          Expanded(
            child: PitchKitListener(
              profile: _selectedProfile,
              onResult: (result) {
                setState(() {
                  if (result is NoteTuningResult) {
                    _noteName = result.name;
                    _freq = result.freq;
                    _cents = result.cents.round();
                  } else if (result is SilenceTuningResult) {
                    _noteName = '-';
                    _freq = 0.0;
                    _cents = 0;
                  }
                });
              },
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _noteName,
                      style: Theme.of(context).textTheme.displayLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _freq > 0
                          ? '${_freq.toStringAsFixed(2)} Hz'
                          : '正在聆聽...',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    // 簡單的音分指示
                    Text(
                      _freq > 0
                          ? (_cents.abs() <= 5
                              ? '✅ 準了'
                              : (_cents > 0 ? '偏高 $_cents cents' : '偏低 ${-_cents} cents'))
                          : '',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
