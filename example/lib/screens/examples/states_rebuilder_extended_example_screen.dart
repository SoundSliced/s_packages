import 'package:material_ui/material_ui.dart';
import 'package:s_packages/s_packages.dart';

class StatesRebuilderExtendedExampleScreen extends StatefulWidget {
  const StatesRebuilderExtendedExampleScreen({super.key});

  @override
  State<StatesRebuilderExtendedExampleScreen> createState() =>
      _StatesRebuilderExtendedExampleScreenState();
}

class _StatesRebuilderExtendedExampleScreenState
    extends State<StatesRebuilderExtendedExampleScreen> {
  // Basic injected states
  static final counter = 0.inject<int>(autoDispose: false);
  static final isEnabled = false.inject<bool>(autoDispose: false);
  static final userName = 'Guest'.inject<String>(autoDispose: false);

  // Nullable injected state for MultipleStateRebuilderExtension safe-null demo
  static final nullableTag = MyNull.inject<String>(autoDispose: false);

  // Zero-rebuild addListener re-registration tracking
  bool _listenerRegistered = false;
  int _listenerHits = 0;
  int _reRegisterCount = 0;

  void _onCounterNotified() {
    if (!mounted) return;
    setState(() {
      _listenerHits++;
    });
  }

  void _registerOrReRegisterListener() {
    // Re-registering the same callback replaces the previous disposer instead of duplicating
    counter.addListener(_onCounterNotified);
    setState(() {
      _listenerRegistered = true;
      _reRegisterCount++;
    });
  }

  void _unregisterListener() {
    counter.removeListener(_onCounterNotified);
    setState(() {
      _listenerRegistered = false;
    });
  }

  @override
  void dispose() {
    if (_listenerRegistered) {
      counter.removeListener(_onCounterNotified);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('states_rebuilder_extended Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader(
            title: 'Basic Uses',
            subtitle: 'Type-safe builderData, update & boolean toggle',
            color: Colors.blue,
          ),
          const SizedBox(height: 12),

          // Basic Counter + Toggle + String card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    'Single-State builderData',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  counter.builderData<int>(
                    (count) => Text(
                      'Count: $count',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: () => counter.update<int>((s) => s + 1),
                        child: const Text('Increment'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () => counter.update<int>((s) => s - 1),
                        child: const Text('Decrement'),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  isEnabled.builderData<bool>(
                    (enabled) => Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          enabled ? 'Enabled' : 'Disabled',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: enabled ? Colors.green : Colors.red,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Switch(
                          value: enabled,
                          onChanged: (_) => isEnabled.toggle(),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 24),
                  userName.builderData<String>(
                    (name) => Text(
                      'Hello, $name!',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: ['Alice', 'Bob', 'Charlie'].map((name) {
                      return OutlinedButton(
                        onPressed: () => userName.update<String>((_) => name),
                        child: Text(name),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),
          _buildSectionHeader(
            title: 'Advanced Uses',
            subtitle:
                'MultipleStateRebuilderExtension.builderData (empty/null safe) & addListener re-registration',
            color: Colors.deepPurple,
          ),
          const SizedBox(height: 12),

          // MultipleStateRebuilderExtension.builderData
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'MultipleStateRebuilderExtension.builderData',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.deepPurple.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: [counter, isEnabled, userName].builderData(
                      (values) => Text(
                        'Combined: count=${values[0]}, enabled=${values[1]}, user=${values[2]}',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Empty List & Nullable Entry Safe Handling',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  const <Injected<dynamic>>[].builderData(
                    (values) => Text(
                      'Empty list [].builderData -> received ${values.length} items (safe, no crash)',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        color: Colors.green,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        nullableTag.builderData<String?>(
                          (tag) => Text(
                            'nullableTag = ${tag ?? 'null (multi-builder yields emptyWidget)'}',
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        [counter, nullableTag].builderData(
                          (values) => Text(
                            'Multi [counter, nullableTag] rendered: $values',
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                              color: Colors.deepPurple.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton(
                        onPressed: () =>
                            nullableTag.update<String?>((_) => 'Ready'),
                        child: const Text('Set Tag = "Ready"'),
                      ),
                      OutlinedButton(
                        onPressed: () =>
                            nullableTag.update<String?>((_) => null),
                        child: const Text('Set Tag = null'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // addListener re-registration
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'addListener Re-Registration (No Duplicates)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Registered: $_listenerRegistered • Re-register calls: $_reRegisterCount • Listener hits: $_listenerHits',
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Tap "Register / Re-register" multiple times, then increment Counter: hits still increment by 1 per update.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _registerOrReRegisterListener,
                        icon: const Icon(Icons.notifications_active, size: 18),
                        label: const Text('Register / Re-register'),
                      ),
                      OutlinedButton.icon(
                        onPressed:
                            _listenerRegistered ? _unregisterListener : null,
                        icon: const Icon(Icons.notifications_off, size: 18),
                        label: const Text('Remove Listener'),
                      ),
                      OutlinedButton(
                        onPressed: () => counter.update<int>((s) => s + 1),
                        child: const Text('Bump Counter +1'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          OutlinedButton.icon(
            onPressed: () {
              counter.update<int>((_) => 0);
              isEnabled.update<bool>((_) => false);
              userName.update<String>((_) => 'Guest');
              nullableTag.update<String?>((_) => null);
              setState(() => _listenerHits = 0);
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Reset All States'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border(left: BorderSide(color: color, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }
}
