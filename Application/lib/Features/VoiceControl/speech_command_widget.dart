import 'dart:async';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wheelsy_version1_app/Features/VoiceControl/asr_service.dart';
import 'package:wheelsy_version1_app/Features/VoiceControl/audio_service.dart';
import 'package:wheelsy_version1_app/Core/services/ble_service.dart';

enum _State { loading, ready, listeningKeyword, listeningCommand, error }

class SpeechCommandWidget extends StatefulWidget {
  final bool isMicOn;

  const SpeechCommandWidget({Key? key, required this.isMicOn})
    : super(key: key);

  @override
  State<SpeechCommandWidget> createState() => _SpeechCommandWidgetState();
}

class _SpeechCommandWidgetState extends State<SpeechCommandWidget> {
  final _asr = AsrService();
  final _audio = AudioService();

  _State _state = _State.loading;
  String _finalText = '';
  String _partialText = '';
  String _error = '';
  double _progress = 0.0;
  StreamSubscription<double>? _progressSub;

  int _lastMatchIndex = 0;
  bool _resetNextScan = false;

  Timer? _commandTimer;

  @override
  void initState() {
    super.initState();
    _loadModel();
  }

  @override
  void didUpdateWidget(covariant SpeechCommandWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isMicOn != oldWidget.isMicOn) {
      if (widget.isMicOn) {
        if (_state == _State.ready) {
          _startKeywordSpotting();
        }
      } else {
        _stop();
      }
    }
  }

  Future<void> _loadModel() async {
    _progressSub = _asr.downloadProgress.listen((p) {
      if (mounted) setState(() => _progress = p);
    });
    try {
      await _asr.initialize();
      if (mounted) {
        setState(() => _state = _State.ready);
        // Auto-start if mic was already toggled on before model loaded
        if (widget.isMicOn) {
          _startKeywordSpotting();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _state = _State.error;
          _error = e.toString();
        });
      }
    }
  }

  Future<void> _startKeywordSpotting() async {
    if (!await Permission.microphone.request().isGranted) {
      return;
    }

    setState(() {
      _state = _State.listeningKeyword;
      _finalText = '';
      _partialText = '';
    });

    _asr.onResult = _handleAsrResult;
    _asr.onError = (error) {
      if (mounted) {
        setState(() {
          _state = _State.error;
          _error = error;
        });
      }
    };

    await _audio.startListening((chunk) {
      _asr.processChunk(chunk);
    });
  }

  void _handleAsrResult(AsrResult result) {
    if (!mounted || result.text.isEmpty) return;

    if (_state == _State.listeningKeyword) {
      final text = result.text.toLowerCase();

      final keywordVariations = [
        'wheel see',
        'wheels see',
        "we'll see",
        'will see',
        'we will see',
        'well see',
        'while see',
        'will c',
        "we'll c",
        'wheel c',
        'will sea',
        "we'll sea",
        'wheel sea',
        'real see',
        'we\'ll say',
        'will say',
        'wheel say',
        'wilsey',
        'uilsi',
        'will see',
        'wheel see ',
        'wills see',
        'wilson',
        'willis he',
        'when see',
        'wii see',
        'well zee',
        'wheelsy',
        'willie',
        "'s",
        'we\'ll c',
        'well c',
        'wellsie',
        'wilsie',
        'will thee',
        'willis',
        'where is he',
        'will they',
        'well is he',
        'will is he',
        'we see',
        'we c',
        'we sea',
        'we say',
        'we si',
        'weesy',
        'weesi',
        'weesie',
        'wee see',
        'wee sea',
        'wee say',
        'wee c',
        'weecee',
        'weesee',
        'weesea',
        'weesay',
        'weesy',
        'weezey',
        'weezsee',
        'weel see',
        'weel sea',
        'weel say',
        'weel c',
        'weelsy',
        'weelsie',
        'weelsi',
        'weelsey',
        'weelcee',
        'weelzee',
        'weelzie',
        'wealsee',
        'wealsy',
        'wealsie',
        'wealsi',
        'wealsey',
        'wellsy',
        'wellsi',
        'wellsey',
        'wellcee',
        'wellzee',
        'wellzie',
        'well sea',
        'well say',
        'well si',
        'well see',
        'wellsay',
        'welsee',
        'welsea',
        'welsey',
        'welsi',
        'welsie',
        'welsy',
        'welcee',
        'welzee',
        'welzie',
        'wil see',
        'wil sea',
        'wil say',
        'wil c',
        'wil si',
        'wilsey',
        'wilsea',
        'wilcee',
        'wilzie',
        'wilzee',
        'wilsy',
        'wilsi',
        'wilsie',
        'wilsey',
        'willsy',
        'willsie',
        'willsi',
        'willsay',
        'willsi',
        'willsea',
        'willcee',
        'willzee',
        'willzie',
        'whil see',
        'whil sea',
        'whil say',
        'whilsey',
        'whilsi',
        'whilsie',
        'whilzee',
        'whilzie',
        'whilcee',
        'wheel see',
        'wheel sea',
        'wheel say',
        'wheel c',
        'wheel si',
        'wheelsey',
        'wheelcee',
        'wheelzee',
        'wheelzie',
        'wheelsie',
        'wheelsi',
        'wheelsey',
        'wheelsee',
        'wheelsea',
        'wheesay',
        'wheesy',
        'wheesi',
        'wheezee',
        'wheezie',
        'wheecee',
        'wheecy',
        'weesay',
        'weesey',
        'wees',
        'weesie',
        'weesey',
        'weesi',
        'weesee',
        'weesa',
        'weec',
        'weecee',
        'weezy',
        'weezie',
        'weezee',
        'weasy',
        'weasie',
        'weasee',
        'weasey',
        'weacee',
        'weacy',
        'weazy',
        'weazie',
        'weazey',
        'weazee',
        'wilcee',
        'wilcee',
        'wilsee',
        'wilse',
        'wilsi',
        'wilsey',
        'wilsea',
        'wilcee',
        'wilsey',
        'wilzie',
        'wilzee',
        'welsey',
        'welsee',
        'welsea',
        'welsay',
        'welsi',
        'welsie',
        'welsy',
        'whelsee',
        'whelsea',
        'whelsey',
        'whelsi',
        'whelsie',
        'whelcee',
        'whelzee',
        'whelzie',
        'well thee',
      ];

      final detected = keywordVariations.any((k) => text.contains(k));

      if (detected) {
        _startCommandRecording(result.text);
      } else {
        // User requested not to show partial "weird words" during keyword spotting
        // We do nothing, keeping the text saying 'Say "Wheelsy" to start...'
      }
    } else if (_state == _State.listeningCommand) {
      if (_resetNextScan) {
        _lastMatchIndex = 0;
        _resetNextScan = false;
      }

      final fullText = result.text.toLowerCase();
      if (_lastMatchIndex > fullText.length) {
        _lastMatchIndex = 0;
      }

      final textToScan = fullText.substring(_lastMatchIndex);

      final Map<String, List<String>> commandVariations = {
        'Forward': [
          'forward',
          'forwards',
          'four word',
          'for word',
          'four board',
          'poor word',
          'pour word',
          'pore word',
          'foreword',
          'foreward',
          'farward',
          'furward',
          'fireword',
          'free-word',
          'forwarder',
          'forbird',
          'four-bird',
          'foreboard',
          'floorboard',
          'borward',
          'vorward',
          'perward',
          'pure word',
          'fair word',
          'for ward',
          'fore word',
          'four ward',
          'fore board',
          'forworld',
          'fourworld',
          'foreworld',
          'forwood',
          'fourwood',
          'forewood',
          'foward',
          'fromward',
          'norward',
          'for road',
          'four road',
          'for ride',
          'four ride',
          'free ward',
          'full word',
          'force word',
          'forwarding',
          'forwarded',
          'forwardness'
              "front",
          'brunt',
          'grunt',
          'stunt',
          'blunt',
          'hunt',
          'bunt',
          'punt',
          'runt',
          'font',
          'frond',
          'frown',
          'friend',
          'print',
          'sprint',
          'frost',
          'froth',
          'fright',
          'frond',
          'frown',
          'frown',
          'fron',
          'fror',
          'frer',
          'frer',
          'frer',
          'frer',
          "go-straight",
          'go straight',
          'go strait',
          'go strait',
          'go straightly',
          'go straightway',
          'go straight ahead',
          'straight on',
          'straight forward',
          'straight ahead',
          'strait forward',
          'strait ahead',
          'go strait',
          'go state',
          'go wait',
          'go weight',
          'go late',
          'go great',
          'go freight',
          'ghost straight',
          'no straight',
          'gostraight',
          'gostrate',
          'gostate',
          'go street',
          'go sheet',
          'go seat',
          'go stray',
          'go strain',
          'go stride',
          'go strike',
        ],
        'Backward': [
          'backward',
          'backwards',
          'back word',
          'bag word',
          'mac word',
          'buckwood',
          'buck wood',
          'back ward',
          'pack word',
          'background',
          'blackwood',
          'packward',
          'blankwood',
          'slackword',
          'trackward',
          'backyard',
          'backwood',
          'backwoods',
          'backworld',
          'backboard',
          'backcourt',
          'awkward',
          'baked word',
          'bankwood',
          'bookworm',
          'barkward',
          'back yard',
          'black wood',
          'back board',
          'pack wood',
          'backwater',
          'backroad',
          'backpack',
          'tackward',
          'hackword',
          'jackword',
          'shackwood',
          'quackword',
          'snackword',
          'lackward',
          'duckwood',
          'puckwood',
          'luckword',
          'blockwood',
          'dockward',
          'rockwood',
          'forward',
          'forwards',
          'wayward',
          'westward',
          'windward',
          'passward',
          'backwind',
          'backround',
          'backbond',
          'backbend',
          'backwash',
          'bad word',
          'bat word',
          'bank ward',
          'bake ward'
              'reverse',
          'go back',
          'go backword',
          'go backward',
          'go backwards',
          'go back straight',
          'go back strait',
          'go back straightly',
          'go back straightway',
          'go back straight ahead',
          'go back on',
          'go back forward',
          'go back ahead',
          'go back strait forward',
          'go back strait ahead',
          'go back state',
          'go back wait',
          'go back weight',
          'go back late',
          'go back great',
          'go back freight',
          'ghost backward',
          'no backward',
          'gobackward',
          'gobackwards',
          'gobackword',
        ],
        'Right': [
          'right',
          'write',
          'kite',
          'light',
          'riding',
          'ride',
          'wright',
          'white',
          'fright',
          'bright',
          'riot',
          'rite',
          'night',
          'knight',
          'might',
          'mite',
          'sight',
          'site',
          'cite',
          'flight',
          'plight',
          'slight',
          'tight',
          'bite',
          'quite',
          'spite',
          'smite',
          'trite',
          'ignite',
          'polite',
          'ripe',
          'rice',
          'rise',
          'rhyme',
          'writing',
          'biting',
          'lighting',
          'wide',
          'hide',
          'side',
          'alright',
          'upright',
          'outright',
          'copyright',
          'blight',
          'fite',
          'sprite',
          'shite',
          'finite',
          'excite',
          'invite',
          'insight',
          'indict',
          'unite',
          'recite',
          'wrought',
          'rut',
          'rout',
          'hype',
          'pipe',
          'wipe',
          'type',
          'gripe',
          'stripe',
          'sniped',
          'wiped',
          'hyped',
          'raid',
          'red',
          'read',
          'rod',
          'rid',
          'righty',
          'rightful',
          'rightly',
          'downright',
          'birthright',
          'playwright',
          'go right',
          'go rightward',
          'go rightwards',
          'go right straight',
          'go right strait',
          'go right straightly',
          'go right straightway',
          'go right straight ahead',
          'go right on',
          'go right forward',
          'go right ahead',
          'go right strait forward',
          'go right strait ahead',
          'go right state',
          'go right wait',
          'go right weight',
          'go right late',
          'go right great',
          'go right freight',
          'ghost right',
          'no right',
          'goright',
          'gorightward',
          'gorightwards',
        ],
        'Left': [
          'left',
          'lift',
          'lips',
          'cleft',
          'laughed',
          'leaf',
          'list',
          'let',
          'theft',
          'heft',
          'deft',
          'loft',
          'soft',
          'daft',
          'raft',
          'craft',
          'shaft',
          'drift',
          'shift',
          'gift',
          'rift',
          'leapt',
          'lept',
          'cuffed',
          'stuffed',
          'coughed',
          'lest',
          'aft',
          'waft',
          'graft',
          'draft',
          'thrift',
          'sift',
          'uplift',
          'strafed',
          'puffed',
          'muffed',
          'bluffed',
          'stiffed',
          'sniffed',
          'scoffed',
          'reefed',
          'briefed',
          'lefty',
          'leant',
          'lent',
          'lint',
          'last',
          'lost',
          'lust',
          'least',
          'shoplift',
          'stageleft',
          'far-left',
          'life',
          'go left',
          'go leftward',
          'go leftwards',
          'go left straight',
          'go left strait',
          'go left straightly',
          'go left straightway',
          'go left straight ahead',
          'go left on',
          'go left forward',
          'go left ahead',
          'go left strait forward',
          'go left strait ahead',
          'go left state',
          'go left wait',
          'go left weight',
          'go left late',
          'go left great',
          'go left freight',
          'ghost left',
          'no left',
          'goleft',
          'goleftward',
          'goleftwards',
        ],
        'Stop': [
          'stop',
          'step',
          'stuff',
          'stomp',
          'top',
          'shop',
          'stub',
          'slop',
          'stuck',
          'stump',
          'stab',
          'steep',
          'strap',
          'strip',
          'drop',
          'crop',
          'prop',
          'flop',
          'soap',
          'soup',
          'swap',
          'snap',
          'skip',
          'ship',
          'stops',
          'stopped',
          'stopping',
          'pop',
          'mop',
          'hop',
          'cop',
          'bop',
          'drop',
          'prop',
          'crop',
          'flop',
          'chop',
          'stob',
          'stopp',
          'swap',
          'plop',
          'clop',
          'glop',
          'whop',
          'swop',
          'unstop',
          'nonstop',
          'doorstop',
          'backstop',
          'pitstop',
          'pawnshop',
          'workshop',
          'sweatshop',
          'giftshop',
          'hiphop',
          'k-pop',
          'stock',
          'stark',
          'stalk',
          'stott',
          'slap',
          'clap',
          'trap',
          'wrap',
          'rap',
          'map',
          'tap',
          'cap',
          'gap',
          'scrap',
          'strap',
          'snap',
          'flap',
          'estop',
          'co-op',
        ],
      };

      while (true) {
        String? canonicalCommand;
        String? matchedVariant;
        int matchIndex = -1;

        final currentScanText = fullText.substring(_lastMatchIndex);

        for (final entry in commandVariations.entries) {
          for (final variant in entry.value) {
            final idx = currentScanText.indexOf(variant);
            if (idx != -1) {
              if (matchIndex == -1 || idx < matchIndex) {
                matchIndex = idx;
                canonicalCommand = entry.key;
                matchedVariant = variant;
              }
            }
          }
        }

        if (canonicalCommand != null) {
          _lastMatchIndex += matchIndex + matchedVariant!.length;

          _commandTimer?.cancel();
          _commandTimer = Timer(const Duration(minutes: 5), () {
            if (!mounted) return;
            setState(() {
              _finalText = 'Listening session ended';
              _partialText = '';
              _state = _State.listeningKeyword;
            });
            _asr.resetStream();
          });

          setState(() {
            _finalText = canonicalCommand!;
            _partialText = '';
          });

          final charMap = {
            'Forward': 'F',
            'Backward': 'B',
            'Right': 'R',
            'Left': 'L',
            'Stop': 'S',
          };
          final charToSend = charMap[canonicalCommand] ?? 'S';
          BleService().sendPayload([charToSend.codeUnitAt(0)]);
        } else {
          break;
        }
      }

      if (result.isEndpoint) {
        _resetNextScan = true;
      }
    }
  }

  void _startCommandRecording(String currentText) {
    setState(() {
      _state = _State.listeningCommand;
      _finalText = '';
      _partialText = currentText;
      _lastMatchIndex = currentText.length;
      _resetNextScan = false;
    });

    _commandTimer?.cancel();
    _commandTimer = Timer(const Duration(minutes: 5), () {
      if (!mounted) return;
      setState(() {
        _finalText = _finalText.isEmpty
            ? 'No command detected'
            : 'Listening session ended';
        _partialText = '';
        _state = _State.listeningKeyword;
      });
      _asr.resetStream();
    });
  }

  Future<void> _stop() async {
    _commandTimer?.cancel();
    await _audio.stopListening();
    _asr.resetStream();
    if (mounted) {
      setState(() {
        if (_partialText.isNotEmpty && _state == _State.listeningCommand) {
          _finalText = _finalText.isEmpty
              ? _partialText
              : '$_finalText\n$_partialText';
        }
        _partialText = '';
        _state = _State.ready;
      });
    }
  }

  @override
  void dispose() {
    _progressSub?.cancel();
    _commandTimer?.cancel();
    _audio.dispose();
    _asr.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isMicOn && _state != _State.error) {
      return const SizedBox.shrink(); // Hide if mic is off
    }

    final hasText = _finalText.isNotEmpty || _partialText.isNotEmpty;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _state == _State.error
              ? Colors.red
              : _state == _State.listeningCommand
              ? Colors.red.withOpacity(0.35)
              : _state == _State.listeningKeyword
              ? Colors.blueAccent.withOpacity(0.35)
              : Colors.white.withOpacity(0.08),
          width: 1.5,
        ),
      ),
      child: _state == _State.error
          ? Text(
              'Error loading model:\n$_error',
              style: const TextStyle(color: Colors.redAccent, fontSize: 13),
              textAlign: TextAlign.center,
            )
          : _state == _State.loading 
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10, width: 10, child: CircularProgressIndicator(strokeWidth: 2)),
                const SizedBox(height: 8),
                Text(
                  'Downloading/Loading AI:\n${(_progress * 100).toStringAsFixed(1)}%',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            )
          : !hasText
          ? Text(
              _state == _State.listeningCommand
                  ? 'Speak your command now…'
                  : _state == _State.listeningKeyword
                  ? 'Say "Wheelsy" to start…'
                  : 'Preparing audio engine...',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white54, fontSize: 14),
            )
          : RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: const TextStyle(fontSize: 16, height: 1.4),
                children: [
                  if (_finalText == 'Forward')
                    const WidgetSpan(
                      child: Icon(
                        Icons.arrow_upward,
                        color: Colors.greenAccent,
                        size: 64,
                      ),
                      alignment: PlaceholderAlignment.middle,
                    )
                  else if (_finalText == 'Backward')
                    const WidgetSpan(
                      child: Icon(
                        Icons.arrow_downward,
                        color: Colors.orangeAccent,
                        size: 64,
                      ),
                      alignment: PlaceholderAlignment.middle,
                    )
                  else if (_finalText == 'Right')
                    const WidgetSpan(
                      child: Icon(
                        Icons.arrow_forward,
                        color: Colors.blueAccent,
                        size: 64,
                      ),
                      alignment: PlaceholderAlignment.middle,
                    )
                  else if (_finalText == 'Left')
                    const WidgetSpan(
                      child: Icon(
                        Icons.arrow_back,
                        color: Colors.purpleAccent,
                        size: 64,
                      ),
                      alignment: PlaceholderAlignment.middle,
                    )
                  else if (_finalText == 'Stop')
                    const WidgetSpan(
                      child: Icon(
                        Icons.stop_circle,
                        color: Colors.redAccent,
                        size: 64,
                      ),
                      alignment: PlaceholderAlignment.middle,
                    )
                  else if (_finalText.isNotEmpty)
                    TextSpan(
                      text: _finalText,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
