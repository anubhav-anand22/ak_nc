// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tmpDb.dart';

// ignore_for_file: type=lint
class $TodoItemsTable extends TodoItems
    with TableInfo<$TodoItemsTable, TodoItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TodoItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 6,
      maxTextLength: 32,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, title, content, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'todo_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<TodoItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['body']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TodoItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TodoItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
    );
  }

  @override
  $TodoItemsTable createAlias(String alias) {
    return $TodoItemsTable(attachedDatabase, alias);
  }
}

class TodoItem extends DataClass implements Insertable<TodoItem> {
  final int id;
  final String title;
  final String content;
  final DateTime? createdAt;
  const TodoItem({
    required this.id,
    required this.title,
    required this.content,
    this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(content);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    return map;
  }

  TodoItemsCompanion toCompanion(bool nullToAbsent) {
    return TodoItemsCompanion(
      id: Value(id),
      title: Value(title),
      content: Value(content),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
    );
  }

  factory TodoItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TodoItem(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String>(json['content']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String>(content),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
    };
  }

  TodoItem copyWith({
    int? id,
    String? title,
    String? content,
    Value<DateTime?> createdAt = const Value.absent(),
  }) => TodoItem(
    id: id ?? this.id,
    title: title ?? this.title,
    content: content ?? this.content,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
  );
  TodoItem copyWithCompanion(TodoItemsCompanion data) {
    return TodoItem(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TodoItem(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, content, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TodoItem &&
          other.id == this.id &&
          other.title == this.title &&
          other.content == this.content &&
          other.createdAt == this.createdAt);
}

class TodoItemsCompanion extends UpdateCompanion<TodoItem> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> content;
  final Value<DateTime?> createdAt;
  const TodoItemsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  TodoItemsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required String content,
    this.createdAt = const Value.absent(),
  }) : title = Value(title),
       content = Value(content);
  static Insertable<TodoItem> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? content,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (content != null) 'body': content,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  TodoItemsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? content,
    Value<DateTime?>? createdAt,
  }) {
    return TodoItemsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['body'] = Variable<String>(content.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TodoItemsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ImgListTable extends ImgList with TableInfo<$ImgListTable, ImgListData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ImgListTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _chapUrlMeta = const VerificationMeta(
    'chapUrl',
  );
  @override
  late final GeneratedColumn<String> chapUrl = GeneratedColumn<String>(
    'chap_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [chapUrl, content];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'img_list';
  @override
  VerificationContext validateIntegrity(
    Insertable<ImgListData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('chap_url')) {
      context.handle(
        _chapUrlMeta,
        chapUrl.isAcceptableOrUnknown(data['chap_url']!, _chapUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_chapUrlMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {chapUrl};
  @override
  ImgListData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ImgListData(
      chapUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chap_url'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
    );
  }

  @override
  $ImgListTable createAlias(String alias) {
    return $ImgListTable(attachedDatabase, alias);
  }
}

class ImgListData extends DataClass implements Insertable<ImgListData> {
  final String chapUrl;
  final String content;
  const ImgListData({required this.chapUrl, required this.content});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['chap_url'] = Variable<String>(chapUrl);
    map['content'] = Variable<String>(content);
    return map;
  }

  ImgListCompanion toCompanion(bool nullToAbsent) {
    return ImgListCompanion(chapUrl: Value(chapUrl), content: Value(content));
  }

  factory ImgListData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ImgListData(
      chapUrl: serializer.fromJson<String>(json['chapUrl']),
      content: serializer.fromJson<String>(json['content']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'chapUrl': serializer.toJson<String>(chapUrl),
      'content': serializer.toJson<String>(content),
    };
  }

  ImgListData copyWith({String? chapUrl, String? content}) => ImgListData(
    chapUrl: chapUrl ?? this.chapUrl,
    content: content ?? this.content,
  );
  ImgListData copyWithCompanion(ImgListCompanion data) {
    return ImgListData(
      chapUrl: data.chapUrl.present ? data.chapUrl.value : this.chapUrl,
      content: data.content.present ? data.content.value : this.content,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ImgListData(')
          ..write('chapUrl: $chapUrl, ')
          ..write('content: $content')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(chapUrl, content);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ImgListData &&
          other.chapUrl == this.chapUrl &&
          other.content == this.content);
}

class ImgListCompanion extends UpdateCompanion<ImgListData> {
  final Value<String> chapUrl;
  final Value<String> content;
  final Value<int> rowid;
  const ImgListCompanion({
    this.chapUrl = const Value.absent(),
    this.content = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ImgListCompanion.insert({
    required String chapUrl,
    required String content,
    this.rowid = const Value.absent(),
  }) : chapUrl = Value(chapUrl),
       content = Value(content);
  static Insertable<ImgListData> custom({
    Expression<String>? chapUrl,
    Expression<String>? content,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (chapUrl != null) 'chap_url': chapUrl,
      if (content != null) 'content': content,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ImgListCompanion copyWith({
    Value<String>? chapUrl,
    Value<String>? content,
    Value<int>? rowid,
  }) {
    return ImgListCompanion(
      chapUrl: chapUrl ?? this.chapUrl,
      content: content ?? this.content,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (chapUrl.present) {
      map['chap_url'] = Variable<String>(chapUrl.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ImgListCompanion(')
          ..write('chapUrl: $chapUrl, ')
          ..write('content: $content, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NovelParaListTable extends NovelParaList
    with TableInfo<$NovelParaListTable, NovelParaListData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NovelParaListTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _chapUrlMeta = const VerificationMeta(
    'chapUrl',
  );
  @override
  late final GeneratedColumn<String> chapUrl = GeneratedColumn<String>(
    'chap_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _headerTitleMeta = const VerificationMeta(
    'headerTitle',
  );
  @override
  late final GeneratedColumn<String> headerTitle = GeneratedColumn<String>(
    'header_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [chapUrl, content, headerTitle];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'novel_para_list';
  @override
  VerificationContext validateIntegrity(
    Insertable<NovelParaListData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('chap_url')) {
      context.handle(
        _chapUrlMeta,
        chapUrl.isAcceptableOrUnknown(data['chap_url']!, _chapUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_chapUrlMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('header_title')) {
      context.handle(
        _headerTitleMeta,
        headerTitle.isAcceptableOrUnknown(
          data['header_title']!,
          _headerTitleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_headerTitleMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {chapUrl};
  @override
  NovelParaListData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NovelParaListData(
      chapUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chap_url'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      headerTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}header_title'],
      )!,
    );
  }

  @override
  $NovelParaListTable createAlias(String alias) {
    return $NovelParaListTable(attachedDatabase, alias);
  }
}

class NovelParaListData extends DataClass
    implements Insertable<NovelParaListData> {
  final String chapUrl;
  final String content;
  final String headerTitle;
  const NovelParaListData({
    required this.chapUrl,
    required this.content,
    required this.headerTitle,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['chap_url'] = Variable<String>(chapUrl);
    map['content'] = Variable<String>(content);
    map['header_title'] = Variable<String>(headerTitle);
    return map;
  }

  NovelParaListCompanion toCompanion(bool nullToAbsent) {
    return NovelParaListCompanion(
      chapUrl: Value(chapUrl),
      content: Value(content),
      headerTitle: Value(headerTitle),
    );
  }

  factory NovelParaListData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NovelParaListData(
      chapUrl: serializer.fromJson<String>(json['chapUrl']),
      content: serializer.fromJson<String>(json['content']),
      headerTitle: serializer.fromJson<String>(json['headerTitle']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'chapUrl': serializer.toJson<String>(chapUrl),
      'content': serializer.toJson<String>(content),
      'headerTitle': serializer.toJson<String>(headerTitle),
    };
  }

  NovelParaListData copyWith({
    String? chapUrl,
    String? content,
    String? headerTitle,
  }) => NovelParaListData(
    chapUrl: chapUrl ?? this.chapUrl,
    content: content ?? this.content,
    headerTitle: headerTitle ?? this.headerTitle,
  );
  NovelParaListData copyWithCompanion(NovelParaListCompanion data) {
    return NovelParaListData(
      chapUrl: data.chapUrl.present ? data.chapUrl.value : this.chapUrl,
      content: data.content.present ? data.content.value : this.content,
      headerTitle: data.headerTitle.present
          ? data.headerTitle.value
          : this.headerTitle,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NovelParaListData(')
          ..write('chapUrl: $chapUrl, ')
          ..write('content: $content, ')
          ..write('headerTitle: $headerTitle')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(chapUrl, content, headerTitle);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NovelParaListData &&
          other.chapUrl == this.chapUrl &&
          other.content == this.content &&
          other.headerTitle == this.headerTitle);
}

class NovelParaListCompanion extends UpdateCompanion<NovelParaListData> {
  final Value<String> chapUrl;
  final Value<String> content;
  final Value<String> headerTitle;
  final Value<int> rowid;
  const NovelParaListCompanion({
    this.chapUrl = const Value.absent(),
    this.content = const Value.absent(),
    this.headerTitle = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NovelParaListCompanion.insert({
    required String chapUrl,
    required String content,
    required String headerTitle,
    this.rowid = const Value.absent(),
  }) : chapUrl = Value(chapUrl),
       content = Value(content),
       headerTitle = Value(headerTitle);
  static Insertable<NovelParaListData> custom({
    Expression<String>? chapUrl,
    Expression<String>? content,
    Expression<String>? headerTitle,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (chapUrl != null) 'chap_url': chapUrl,
      if (content != null) 'content': content,
      if (headerTitle != null) 'header_title': headerTitle,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NovelParaListCompanion copyWith({
    Value<String>? chapUrl,
    Value<String>? content,
    Value<String>? headerTitle,
    Value<int>? rowid,
  }) {
    return NovelParaListCompanion(
      chapUrl: chapUrl ?? this.chapUrl,
      content: content ?? this.content,
      headerTitle: headerTitle ?? this.headerTitle,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (chapUrl.present) {
      map['chap_url'] = Variable<String>(chapUrl.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (headerTitle.present) {
      map['header_title'] = Variable<String>(headerTitle.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NovelParaListCompanion(')
          ..write('chapUrl: $chapUrl, ')
          ..write('content: $content, ')
          ..write('headerTitle: $headerTitle, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$TmpDatabase extends GeneratedDatabase {
  _$TmpDatabase(QueryExecutor e) : super(e);
  $TmpDatabaseManager get managers => $TmpDatabaseManager(this);
  late final $TodoItemsTable todoItems = $TodoItemsTable(this);
  late final $ImgListTable imgList = $ImgListTable(this);
  late final $NovelParaListTable novelParaList = $NovelParaListTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    todoItems,
    imgList,
    novelParaList,
  ];
}

typedef $$TodoItemsTableCreateCompanionBuilder =
    TodoItemsCompanion Function({
      Value<int> id,
      required String title,
      required String content,
      Value<DateTime?> createdAt,
    });
typedef $$TodoItemsTableUpdateCompanionBuilder =
    TodoItemsCompanion Function({
      Value<int> id,
      Value<String> title,
      Value<String> content,
      Value<DateTime?> createdAt,
    });

class $$TodoItemsTableFilterComposer
    extends Composer<_$TmpDatabase, $TodoItemsTable> {
  $$TodoItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TodoItemsTableOrderingComposer
    extends Composer<_$TmpDatabase, $TodoItemsTable> {
  $$TodoItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TodoItemsTableAnnotationComposer
    extends Composer<_$TmpDatabase, $TodoItemsTable> {
  $$TodoItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$TodoItemsTableTableManager
    extends
        RootTableManager<
          _$TmpDatabase,
          $TodoItemsTable,
          TodoItem,
          $$TodoItemsTableFilterComposer,
          $$TodoItemsTableOrderingComposer,
          $$TodoItemsTableAnnotationComposer,
          $$TodoItemsTableCreateCompanionBuilder,
          $$TodoItemsTableUpdateCompanionBuilder,
          (TodoItem, BaseReferences<_$TmpDatabase, $TodoItemsTable, TodoItem>),
          TodoItem,
          PrefetchHooks Function()
        > {
  $$TodoItemsTableTableManager(_$TmpDatabase db, $TodoItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TodoItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TodoItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TodoItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
              }) => TodoItemsCompanion(
                id: id,
                title: title,
                content: content,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required String content,
                Value<DateTime?> createdAt = const Value.absent(),
              }) => TodoItemsCompanion.insert(
                id: id,
                title: title,
                content: content,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TodoItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$TmpDatabase,
      $TodoItemsTable,
      TodoItem,
      $$TodoItemsTableFilterComposer,
      $$TodoItemsTableOrderingComposer,
      $$TodoItemsTableAnnotationComposer,
      $$TodoItemsTableCreateCompanionBuilder,
      $$TodoItemsTableUpdateCompanionBuilder,
      (TodoItem, BaseReferences<_$TmpDatabase, $TodoItemsTable, TodoItem>),
      TodoItem,
      PrefetchHooks Function()
    >;
typedef $$ImgListTableCreateCompanionBuilder =
    ImgListCompanion Function({
      required String chapUrl,
      required String content,
      Value<int> rowid,
    });
typedef $$ImgListTableUpdateCompanionBuilder =
    ImgListCompanion Function({
      Value<String> chapUrl,
      Value<String> content,
      Value<int> rowid,
    });

class $$ImgListTableFilterComposer
    extends Composer<_$TmpDatabase, $ImgListTable> {
  $$ImgListTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get chapUrl => $composableBuilder(
    column: $table.chapUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ImgListTableOrderingComposer
    extends Composer<_$TmpDatabase, $ImgListTable> {
  $$ImgListTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get chapUrl => $composableBuilder(
    column: $table.chapUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ImgListTableAnnotationComposer
    extends Composer<_$TmpDatabase, $ImgListTable> {
  $$ImgListTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get chapUrl =>
      $composableBuilder(column: $table.chapUrl, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);
}

class $$ImgListTableTableManager
    extends
        RootTableManager<
          _$TmpDatabase,
          $ImgListTable,
          ImgListData,
          $$ImgListTableFilterComposer,
          $$ImgListTableOrderingComposer,
          $$ImgListTableAnnotationComposer,
          $$ImgListTableCreateCompanionBuilder,
          $$ImgListTableUpdateCompanionBuilder,
          (
            ImgListData,
            BaseReferences<_$TmpDatabase, $ImgListTable, ImgListData>,
          ),
          ImgListData,
          PrefetchHooks Function()
        > {
  $$ImgListTableTableManager(_$TmpDatabase db, $ImgListTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ImgListTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ImgListTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ImgListTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> chapUrl = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ImgListCompanion(
                chapUrl: chapUrl,
                content: content,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String chapUrl,
                required String content,
                Value<int> rowid = const Value.absent(),
              }) => ImgListCompanion.insert(
                chapUrl: chapUrl,
                content: content,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ImgListTableProcessedTableManager =
    ProcessedTableManager<
      _$TmpDatabase,
      $ImgListTable,
      ImgListData,
      $$ImgListTableFilterComposer,
      $$ImgListTableOrderingComposer,
      $$ImgListTableAnnotationComposer,
      $$ImgListTableCreateCompanionBuilder,
      $$ImgListTableUpdateCompanionBuilder,
      (ImgListData, BaseReferences<_$TmpDatabase, $ImgListTable, ImgListData>),
      ImgListData,
      PrefetchHooks Function()
    >;
typedef $$NovelParaListTableCreateCompanionBuilder =
    NovelParaListCompanion Function({
      required String chapUrl,
      required String content,
      required String headerTitle,
      Value<int> rowid,
    });
typedef $$NovelParaListTableUpdateCompanionBuilder =
    NovelParaListCompanion Function({
      Value<String> chapUrl,
      Value<String> content,
      Value<String> headerTitle,
      Value<int> rowid,
    });

class $$NovelParaListTableFilterComposer
    extends Composer<_$TmpDatabase, $NovelParaListTable> {
  $$NovelParaListTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get chapUrl => $composableBuilder(
    column: $table.chapUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get headerTitle => $composableBuilder(
    column: $table.headerTitle,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NovelParaListTableOrderingComposer
    extends Composer<_$TmpDatabase, $NovelParaListTable> {
  $$NovelParaListTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get chapUrl => $composableBuilder(
    column: $table.chapUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get headerTitle => $composableBuilder(
    column: $table.headerTitle,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NovelParaListTableAnnotationComposer
    extends Composer<_$TmpDatabase, $NovelParaListTable> {
  $$NovelParaListTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get chapUrl =>
      $composableBuilder(column: $table.chapUrl, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get headerTitle => $composableBuilder(
    column: $table.headerTitle,
    builder: (column) => column,
  );
}

class $$NovelParaListTableTableManager
    extends
        RootTableManager<
          _$TmpDatabase,
          $NovelParaListTable,
          NovelParaListData,
          $$NovelParaListTableFilterComposer,
          $$NovelParaListTableOrderingComposer,
          $$NovelParaListTableAnnotationComposer,
          $$NovelParaListTableCreateCompanionBuilder,
          $$NovelParaListTableUpdateCompanionBuilder,
          (
            NovelParaListData,
            BaseReferences<
              _$TmpDatabase,
              $NovelParaListTable,
              NovelParaListData
            >,
          ),
          NovelParaListData,
          PrefetchHooks Function()
        > {
  $$NovelParaListTableTableManager(_$TmpDatabase db, $NovelParaListTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NovelParaListTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NovelParaListTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NovelParaListTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> chapUrl = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String> headerTitle = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NovelParaListCompanion(
                chapUrl: chapUrl,
                content: content,
                headerTitle: headerTitle,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String chapUrl,
                required String content,
                required String headerTitle,
                Value<int> rowid = const Value.absent(),
              }) => NovelParaListCompanion.insert(
                chapUrl: chapUrl,
                content: content,
                headerTitle: headerTitle,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NovelParaListTableProcessedTableManager =
    ProcessedTableManager<
      _$TmpDatabase,
      $NovelParaListTable,
      NovelParaListData,
      $$NovelParaListTableFilterComposer,
      $$NovelParaListTableOrderingComposer,
      $$NovelParaListTableAnnotationComposer,
      $$NovelParaListTableCreateCompanionBuilder,
      $$NovelParaListTableUpdateCompanionBuilder,
      (
        NovelParaListData,
        BaseReferences<_$TmpDatabase, $NovelParaListTable, NovelParaListData>,
      ),
      NovelParaListData,
      PrefetchHooks Function()
    >;

class $TmpDatabaseManager {
  final _$TmpDatabase _db;
  $TmpDatabaseManager(this._db);
  $$TodoItemsTableTableManager get todoItems =>
      $$TodoItemsTableTableManager(_db, _db.todoItems);
  $$ImgListTableTableManager get imgList =>
      $$ImgListTableTableManager(_db, _db.imgList);
  $$NovelParaListTableTableManager get novelParaList =>
      $$NovelParaListTableTableManager(_db, _db.novelParaList);
}
