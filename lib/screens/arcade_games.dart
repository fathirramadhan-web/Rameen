import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../core/rust_bridge.dart';
import '../data/curriculum_data.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/rameen_theme.dart';
import '../widgets/rameen_brand.dart';

/// 1. KANA INVADERS — Blast the descending Kana matching the prompt!
class KanaInvadersScreen extends StatefulWidget {
  const KanaInvadersScreen({super.key});

  @override
  State<KanaInvadersScreen> createState() => _KanaInvadersScreenState();
}

class _KanaInvadersScreenState extends State<KanaInvadersScreen> {
  final _rng = Random();
  late List<KanaChar> _grid;
  late KanaChar _target;
  int _score = 0;
  int _wave = 1;
  int _combo = 0;
  int _hearts = 3;
  String _status = 'TAP THE MATCHING KANA!';
  bool _gameOver = false;

  @override
  void initState() {
    super.initState();
    _spawnWave();
  }

  void _spawnWave() {
    final pool = List<KanaChar>.from(CurriculumData.hiraganaList)..shuffle(_rng);
    _grid = pool.take(12).toList();
    _target = _grid[_rng.nextInt(_grid.length)];
  }

  void _shoot(KanaChar picked) {
    if (_gameOver) return;
    if (picked.kana == _target.kana) {
      _combo += 1;
      final pts = RustCoreBridge.instance.calcArcadePoints(100, _combo, 20);
      setState(() {
        _score += pts;
        _status = 'DIRECT HIT! +$pts PTS (COMBO x$_combo)';
        _grid.remove(picked);
        if (_grid.length <= 4) {
          _wave += 1;
          _spawnWave();
        } else {
          _target = _grid[_rng.nextInt(_grid.length)];
        }
      });
    } else {
      setState(() {
        _combo = 0;
        _hearts -= 1;
        _status = 'MISS! ${picked.kana} = ${picked.romaji}';
        if (_hearts <= 0) {
          _gameOver = true;
          AppStateScope.of(context).addXp((_score ~/ 40).clamp(10, 120));
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RameenColors.arcadeBg,
      appBar: AppBar(
        backgroundColor: RameenColors.arcadeBg,
        foregroundColor: RameenColors.arcadeAccent,
        title: const Text(
          'KANA INVADERS',
          style: TextStyle(fontFamily: 'DotGothic16', letterSpacing: 1.4),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Arcade HUD
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: RameenColors.arcadePanel,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: RameenColors.arcadeAccent, width: 2),
              ),
              child: Row(
                children: [
                  const Text(
                    'SHOOT:',
                    style: TextStyle(
                      fontFamily: 'DotGothic16',
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: RameenColors.arcadeAccent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _target.romaji.toUpperCase(),
                      style: const TextStyle(
                        fontFamily: 'DotGothic16',
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: RameenColors.arcadeBg,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'SCORE ${_score.toString().padLeft(6, '0')}',
                        style: const TextStyle(
                          fontFamily: 'DotGothic16',
                          color: RameenColors.arcadeMint,
                          fontSize: 14,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            'W$_wave  ',
                            style: const TextStyle(
                              fontFamily: 'DotGothic16',
                              color: Colors.white60,
                              fontSize: 13,
                            ),
                          ),
                          ...List.generate(
                            3,
                            (i) => Icon(
                              Icons.favorite_rounded,
                              size: 16,
                              color: i < _hearts
                                  ? RameenColors.arcadeCoral
                                  : Colors.white24,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _status,
              style: const TextStyle(
                fontFamily: 'DotGothic16',
                color: RameenColors.arcadeAccent,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _gameOver
                  ? _ArcadeGameOverCard(
                      score: _score,
                      onRetry: () => setState(() {
                        _score = 0;
                        _wave = 1;
                        _combo = 0;
                        _hearts = 3;
                        _gameOver = false;
                        _status = 'READY!';
                        _spawnWave();
                      }),
                    )
                  : GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                      ),
                      itemCount: _grid.length,
                      itemBuilder: (_, idx) {
                        final item = _grid[idx];
                        final rowColors = [
                          const Color(0xFFFF8BA7),
                          const Color(0xFFFFC857),
                          const Color(0xFF6CE5B1),
                        ];
                        final tint = rowColors[(idx ~/ 4) % rowColors.length];
                        return GestureDetector(
                          onTap: () => _shoot(item),
                          child: Container(
                            decoration: BoxDecoration(
                              color: tint.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: tint, width: 2),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              item.kana,
                              style: TextStyle(
                                fontFamily: 'DotGothic16',
                                fontSize: 30,
                                color: tint,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            // Player Laser Cannon Base
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  PixelAvatarWidget(
                    config: AppStateScope.of(context).avatar,
                    size: 46,
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'COMBO SCORING ACTIVE',
                    style: TextStyle(
                      fontFamily: 'DotGothic16',
                      color: Colors.white38,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 2. KOTOBA DASH — 3-Lane Highway Word Runner!
class KotobaDashScreen extends StatefulWidget {
  const KotobaDashScreen({super.key});

  @override
  State<KotobaDashScreen> createState() => _KotobaDashScreenState();
}

class _KotobaDashScreenState extends State<KotobaDashScreen> {
  final _rng = Random();
  int _lane = 1; // 0 left, 1 center, 2 right
  double _gateY = 0.0; // 0.0 top -> 1.0 bottom
  late VocabItem _target;
  late List<VocabItem> _lanes;
  int _score = 0;
  int _combo = 0;
  int _hearts = 3;
  bool _gameOver = false;
  String _banner = 'STEER INTO THE MATCHING WORD!';
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _nextRound();
    _startLoop();
  }

  void _startLoop() {
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(milliseconds: 55), (_) {
      if (!mounted || _gameOver) return;
      setState(() {
        _gateY += 0.022;
        if (_gateY >= 0.92) {
          final hit = _lanes[_lane];
          if (hit.id == _target.id) {
            _combo += 1;
            final pts = RustCoreBridge.instance.calcArcadePoints(150, _combo, 30);
            _score += pts;
            _banner = 'NICE DASH! +$pts (x$_combo)';
          } else {
            _combo = 0;
            _hearts -= 1;
            _banner = 'OOPS! ${_target.meaningEn} = ${_target.japanese}';
            AppStateScope.of(context).recordArcadeMiss(_target.id);
            if (_hearts <= 0) {
              _gameOver = true;
              AppStateScope.of(context).addXp((_score ~/ 40).clamp(10, 120));
            }
          }
          if (!_gameOver) _nextRound();
        }
      });
    });
  }

  void _nextRound() {
    final pool = List<VocabItem>.from(CurriculumData.vocabBank)..shuffle(_rng);
    _lanes = pool.take(3).toList();
    _target = _lanes[_rng.nextInt(3)];
    _gateY = 0.04;
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    return Scaffold(
      backgroundColor: RameenColors.arcadeBg,
      appBar: AppBar(
        backgroundColor: RameenColors.arcadeBg,
        foregroundColor: RameenColors.arcadeAccent,
        title: const Text('KOTOBA DASH',
            style: TextStyle(fontFamily: 'DotGothic16')),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Prompt Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: RameenColors.bgLight,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: List.generate(
                          3,
                          (i) => Icon(
                            Icons.favorite_rounded,
                            size: 18,
                            color: i < _hearts
                                ? RameenColors.crimson
                                : Colors.black12,
                          ),
                        ),
                      ),
                      Text(
                        'SCORE $_score · x$_combo',
                        style: const TextStyle(
                          fontFamily: 'DotGothic16',
                          fontWeight: FontWeight.w800,
                          color: RameenColors.primaryDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    state.isId ? _target.meaningId : _target.meaningEn,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: RameenColors.inkDark,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _banner,
              style: const TextStyle(
                fontFamily: 'DotGothic16',
                color: RameenColors.arcadeAccent,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _gameOver
                  ? _ArcadeGameOverCard(
                      score: _score,
                      onRetry: () {
                        setState(() {
                          _score = 0;
                          _combo = 0;
                          _hearts = 3;
                          _gameOver = false;
                          _lane = 1;
                          _nextRound();
                        });
                        _startLoop();
                      },
                    )
                  : LayoutBuilder(
                      builder: (_, box) {
                        final laneW = box.maxWidth / 3;
                        return Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0xFF2E1E19), Color(0xFF1A1210)],
                            ),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: RameenColors.arcadeAccent
                                  .withValues(alpha: 0.4),
                            ),
                          ),
                          child: Stack(
                            children: [
                              // Lane dividers
                              Positioned(
                                left: laneW,
                                top: 0,
                                bottom: 0,
                                child: Container(
                                    width: 2, color: Colors.white12),
                              ),
                              Positioned(
                                left: laneW * 2,
                                top: 0,
                                bottom: 0,
                                child: Container(
                                    width: 2, color: Colors.white12),
                              ),
                              // Incoming 3 word gates
                              Positioned(
                                top: _gateY * (box.maxHeight - 120),
                                left: 0,
                                right: 0,
                                child: Row(
                                  children: List.generate(3, (i) {
                                    return Expanded(
                                      child: GestureDetector(
                                        onTap: () => setState(() => _lane = i),
                                        child: Container(
                                          margin: const EdgeInsets.symmetric(
                                              horizontal: 6),
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 14, horizontal: 4),
                                          decoration: BoxDecoration(
                                            color: RameenColors.primary,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            border: Border.all(
                                              color: _lane == i
                                                  ? RameenColors.arcadeAccent
                                                  : Colors.white30,
                                              width: 2,
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            _lanes[i].japanese,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 17,
                                              fontWeight: FontWeight.w800,
                                              fontFamily: 'KleeOne',
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                              // Runner Pixel Avatar
                              AnimatedPositioned(
                                duration: const Duration(milliseconds: 110),
                                bottom: 16,
                                left: _lane * laneW + (laneW - 52) / 2,
                                child: PixelAvatarWidget(
                                  config: state.avatar,
                                  size: 52,
                                  fullBody: true,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (final item in [
                  (0, 'LEFT', Icons.chevron_left_rounded),
                  (1, 'MID', Icons.keyboard_arrow_up_rounded),
                  (2, 'RIGHT', Icons.chevron_right_rounded),
                ])
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _lane == item.$1
                              ? RameenColors.arcadeAccent
                              : RameenColors.arcadePanel,
                          foregroundColor: _lane == item.$1
                              ? RameenColors.arcadeBg
                              : Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                        ),
                        onPressed: () => setState(() => _lane = item.$1),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (item.$1 != 2) Icon(item.$3, size: 20),
                              Text(
                                item.$2,
                                style: const TextStyle(
                                  fontFamily: 'DotGothic16',
                                  fontSize: 15,
                                ),
                              ),
                              if (item.$1 == 2) Icon(item.$3, size: 20),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 3. KANJI MAZE — Grab the target Kanji while dodging the patrolling Oni!
class KanjiMazeScreen extends StatefulWidget {
  const KanjiMazeScreen({super.key});

  @override
  State<KanjiMazeScreen> createState() => _KanjiMazeScreenState();
}

class _KanjiMazeScreenState extends State<KanjiMazeScreen> {
  static const int _rows = 6;
  static const int _cols = 6;
  final _rng = Random();
  int _px = 0, _py = 5;
  int _oniX = 5, _oniY = 0;
  int _targetX = 4, _targetY = 2;
  int _decoyX = 1, _decoyY = 1;
  late VocabItem _target;
  late VocabItem _decoy;
  int _score = 0;
  int _stage = 1;
  int _hearts = 3;
  bool _gameOver = false;
  Timer? _oniTimer;

  static const Set<String> _walls = {'2,1', '2,2', '3,4', '1,3', '4,4'};

  @override
  void initState() {
    super.initState();
    _spawnStage();
    _oniTimer = Timer.periodic(const Duration(milliseconds: 900), (_) {
      if (!mounted || _gameOver) return;
      _moveOni();
    });
  }

  void _spawnStage() {
    final pool = CurriculumData.vocabBank
        .where((v) => v.category == 'kanji')
        .toList()
      ..shuffle(_rng);
    _target = pool[0];
    _decoy = pool[1];
    _px = 0;
    _py = 5;
    _oniX = 5;
    _oniY = 0;
    _targetX = _rng.nextBool() ? 4 : 5;
    _targetY = _rng.nextBool() ? 2 : 3;
    _decoyX = 1;
    _decoyY = 1;
  }

  void _applyMazeDamage({bool resetPlayer = false}) {
    _hearts -= 1;
    if (resetPlayer) {
      _px = 0;
      _py = 5;
    }
    if (_hearts <= 0 && !_gameOver) {
      _gameOver = true;
      AppStateScope.of(context).addXp((_score ~/ 30).clamp(10, 120));
    }
  }

  void _moveOni() {
    final dx = (_px - _oniX).sign;
    final dy = (_py - _oniY).sign;
    int nx = _oniX, ny = _oniY;
    if (_rng.nextBool() && dx != 0 && !_walls.contains('${_oniX + dx},$_oniY')) {
      nx += dx;
    } else if (dy != 0 && !_walls.contains('$_oniX,${_oniY + dy}')) {
      ny += dy;
    }
    setState(() {
      _oniX = nx.clamp(0, _cols - 1);
      _oniY = ny.clamp(0, _rows - 1);
      if (_oniX == _px && _oniY == _py) {
        _applyMazeDamage(resetPlayer: true);
      }
    });
  }

  void _movePlayer(int dx, int dy) {
    if (_gameOver) return;
    final nx = (_px + dx).clamp(0, _cols - 1);
    final ny = (_py + dy).clamp(0, _rows - 1);
    if (_walls.contains('$nx,$ny')) return;
    setState(() {
      _px = nx;
      _py = ny;
      if (_px == _targetX && _py == _targetY) {
        _score += RustCoreBridge.instance.calcArcadePoints(200, _stage, 50);
        _stage += 1;
        _spawnStage();
      } else if (_px == _decoyX && _py == _decoyY) {
        AppStateScope.of(context).recordArcadeMiss(_target.id);
        _decoyX = -1;
        _applyMazeDamage();
      } else if (_px == _oniX && _py == _oniY) {
        _applyMazeDamage(resetPlayer: true);
      }
    });
  }

  @override
  void dispose() {
    _oniTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    return Scaffold(
      backgroundColor: RameenColors.arcadeBg,
      appBar: AppBar(
        backgroundColor: RameenColors.arcadeBg,
        foregroundColor: RameenColors.arcadeAccent,
        title: const Text('KANJI MAZE',
            style: TextStyle(fontFamily: 'DotGothic16')),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: RameenColors.arcadePanel,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: RameenColors.arcadeMint, width: 1.8),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'FIND: "${_target.meaningEn.toUpperCase()}"',
                      style: const TextStyle(
                        fontFamily: 'DotGothic16',
                        color: RameenColors.arcadeAccent,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Text(
                    'ST$_stage · $_score  ',
                    style: const TextStyle(
                      fontFamily: 'DotGothic16',
                      color: Colors.white,
                    ),
                  ),
                  ...List.generate(
                    3,
                    (i) => Icon(
                      Icons.favorite_rounded,
                      size: 16,
                      color: i < _hearts
                          ? RameenColors.arcadeCoral
                          : Colors.white24,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: _gameOver
                  ? _ArcadeGameOverCard(
                      score: _score,
                      onRetry: () => setState(() {
                        _score = 0;
                        _stage = 1;
                        _hearts = 3;
                        _gameOver = false;
                        _spawnStage();
                      }),
                    )
                  : AspectRatio(
                      aspectRatio: 1,
                      child: GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: _cols,
                          mainAxisSpacing: 4,
                          crossAxisSpacing: 4,
                        ),
                        itemCount: _rows * _cols,
                        itemBuilder: (_, idx) {
                          final x = idx % _cols;
                          final y = idx ~/ _cols;
                          final isWall = _walls.contains('$x,$y');
                          final isPlayer = x == _px && y == _py;
                          final isOni = x == _oniX && y == _oniY;
                          final isTarget = x == _targetX && y == _targetY;
                          final isDecoy = x == _decoyX && y == _decoyY;

                          return Container(
                            decoration: BoxDecoration(
                              color: isWall
                                  ? RameenColors.primaryDark
                                  : RameenColors.arcadePanel,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isTarget || isDecoy
                                    ? RameenColors.arcadeAccent
                                    : Colors.white10,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: isPlayer
                                ? PixelAvatarWidget(
                                    config: state.avatar, size: 34)
                                : isOni
                                    ? const Text('👹',
                                        style: TextStyle(fontSize: 24))
                                    : isTarget
                                        ? Text(
                                            _target.japanese,
                                            style: const TextStyle(
                                              color: RameenColors.arcadeAccent,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 13,
                                            ),
                                          )
                                        : isDecoy
                                            ? Text(
                                                _decoy.japanese,
                                                style: const TextStyle(
                                                  color:
                                                      RameenColors.arcadeMint,
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 13,
                                                ),
                                              )
                                            : null,
                          );
                        },
                      ),
                    ),
            ),
            const SizedBox(height: 10),
            // Retro D-Pad
            Column(
              children: [
                _DpadBtn(icon: Icons.keyboard_arrow_up_rounded, onTap: () => _movePlayer(0, -1)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _DpadBtn(icon: Icons.keyboard_arrow_left_rounded, onTap: () => _movePlayer(-1, 0)),
                    const SizedBox(width: 48),
                    _DpadBtn(icon: Icons.keyboard_arrow_right_rounded, onTap: () => _movePlayer(1, 0)),
                  ],
                ),
                _DpadBtn(icon: Icons.keyboard_arrow_down_rounded, onTap: () => _movePlayer(0, 1)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DpadBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _DpadBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 54,
        height: 44,
        margin: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: RameenColors.arcadePanel,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: RameenColors.arcadeAccent),
        ),
        child: Icon(icon, color: RameenColors.arcadeAccent, size: 28),
      ),
    );
  }
}

class _ArcadeGameOverCard extends StatelessWidget {
  final int score;
  final VoidCallback onRetry;
  const _ArcadeGameOverCard({required this.score, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: RameenColors.arcadePanel,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: RameenColors.arcadeAccent, width: 2),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'GAME OVER',
              style: TextStyle(
                fontFamily: 'DotGothic16',
                fontSize: 28,
                color: RameenColors.arcadeCoral,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'FINAL SCORE: $score',
              style: const TextStyle(
                fontFamily: 'DotGothic16',
                fontSize: 20,
                color: RameenColors.arcadeMint,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: RameenColors.arcadeAccent,
                foregroundColor: RameenColors.arcadeBg,
              ),
              onPressed: onRetry,
              child: const Text('PLAY AGAIN',
                  style: TextStyle(fontFamily: 'DotGothic16')),
            ),
          ],
        ),
      ),
    );
  }
}
