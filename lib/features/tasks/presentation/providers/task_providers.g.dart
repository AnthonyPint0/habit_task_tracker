// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$taskRepositoryHash() => r'2ae9d1225941c3a05f396878346e511238dcb8f1';

/// See also [taskRepository].
@ProviderFor(taskRepository)
final taskRepositoryProvider = Provider<TaskRepository>.internal(
  taskRepository,
  name: r'taskRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$taskRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TaskRepositoryRef = ProviderRef<TaskRepository>;
String _$tasksHash() => r'38f42e79013ba47801608242f0a41e15f86fb439';

/// See also [tasks].
@ProviderFor(tasks)
final tasksProvider = AutoDisposeProvider<List<TaskItem>>.internal(
  tasks,
  name: r'tasksProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$tasksHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TasksRef = AutoDisposeProviderRef<List<TaskItem>>;
String _$filteredTasksHash() => r'd96312ead5609e57475d328b9c3766f82a294120';

/// See also [filteredTasks].
@ProviderFor(filteredTasks)
final filteredTasksProvider = AutoDisposeProvider<List<TaskItem>>.internal(
  filteredTasks,
  name: r'filteredTasksProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$filteredTasksHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef FilteredTasksRef = AutoDisposeProviderRef<List<TaskItem>>;
String _$taskSearchHash() => r'ee4c5df70000497d3229408851ce6661b7673e37';

/// See also [TaskSearch].
@ProviderFor(TaskSearch)
final taskSearchProvider = NotifierProvider<TaskSearch, String>.internal(
  TaskSearch.new,
  name: r'taskSearchProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$taskSearchHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$TaskSearch = Notifier<String>;
String _$taskFilterStateHash() => r'4b8f67714ba514db6e2700df103b2e292cfbb998';

/// See also [TaskFilterState].
@ProviderFor(TaskFilterState)
final taskFilterStateProvider =
    NotifierProvider<TaskFilterState, TaskFilter>.internal(
      TaskFilterState.new,
      name: r'taskFilterStateProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$taskFilterStateHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$TaskFilterState = Notifier<TaskFilter>;
String _$selectedQuadrantHash() => r'5cea4f43eee39b60a9095fd549dbd768f037ef41';

/// See also [SelectedQuadrant].
@ProviderFor(SelectedQuadrant)
final selectedQuadrantProvider =
    NotifierProvider<SelectedQuadrant, EisenhowerQuadrant?>.internal(
      SelectedQuadrant.new,
      name: r'selectedQuadrantProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$selectedQuadrantHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$SelectedQuadrant = Notifier<EisenhowerQuadrant?>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
