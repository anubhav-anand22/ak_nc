// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mainDb.dart';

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

class $NCTableTable extends NCTable with TableInfo<$NCTableTable, NCTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NCTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _NCIdMeta = const VerificationMeta('NCId');
  @override
  late final GeneratedColumn<String> NCId = GeneratedColumn<String>(
    'n_c_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _NCInfoPageLinkMeta = const VerificationMeta(
    'NCInfoPageLink',
  );
  @override
  late final GeneratedColumn<String> NCInfoPageLink = GeneratedColumn<String>(
    'n_c_info_page_link',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _thumbnailMeta = const VerificationMeta(
    'thumbnail',
  );
  @override
  late final GeneratedColumn<String> thumbnail = GeneratedColumn<String>(
    'thumbnail',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scrapperIdMeta = const VerificationMeta(
    'scrapperId',
  );
  @override
  late final GeneratedColumn<String> scrapperId = GeneratedColumn<String>(
    'scrapper_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagsMeta = const VerificationMeta('tags');
  @override
  late final GeneratedColumn<String> tags = GeneratedColumn<String>(
    'tags',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastReadChapIdMeta = const VerificationMeta(
    'lastReadChapId',
  );
  @override
  late final GeneratedColumn<String> lastReadChapId = GeneratedColumn<String>(
    'last_read_chap_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MainNCTypes, String>
  scrapperNCType = GeneratedColumn<String>(
    'scrapper_n_c_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<MainNCTypes>($NCTableTable.$converterscrapperNCType);
  @override
  late final GeneratedColumnWithTypeConverter<NCStatus?, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<NCStatus?>($NCTableTable.$converterstatusn);
  static const VerificationMeta _isFavMeta = const VerificationMeta('isFav');
  @override
  late final GeneratedColumn<bool> isFav = GeneratedColumn<bool>(
    'is_fav',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_fav" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastReadAtMeta = const VerificationMeta(
    'lastReadAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastReadAt = GeneratedColumn<DateTime>(
    'last_read_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    NCId,
    NCInfoPageLink,
    thumbnail,
    title,
    description,
    scrapperId,
    author,
    tags,
    lastReadChapId,
    scrapperNCType,
    status,
    isFav,
    createdAt,
    updatedAt,
    lastReadAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'n_c_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<NCTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('n_c_id')) {
      context.handle(
        _NCIdMeta,
        NCId.isAcceptableOrUnknown(data['n_c_id']!, _NCIdMeta),
      );
    } else if (isInserting) {
      context.missing(_NCIdMeta);
    }
    if (data.containsKey('n_c_info_page_link')) {
      context.handle(
        _NCInfoPageLinkMeta,
        NCInfoPageLink.isAcceptableOrUnknown(
          data['n_c_info_page_link']!,
          _NCInfoPageLinkMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_NCInfoPageLinkMeta);
    }
    if (data.containsKey('thumbnail')) {
      context.handle(
        _thumbnailMeta,
        thumbnail.isAcceptableOrUnknown(data['thumbnail']!, _thumbnailMeta),
      );
    } else if (isInserting) {
      context.missing(_thumbnailMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('scrapper_id')) {
      context.handle(
        _scrapperIdMeta,
        scrapperId.isAcceptableOrUnknown(data['scrapper_id']!, _scrapperIdMeta),
      );
    } else if (isInserting) {
      context.missing(_scrapperIdMeta);
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('tags')) {
      context.handle(
        _tagsMeta,
        tags.isAcceptableOrUnknown(data['tags']!, _tagsMeta),
      );
    }
    if (data.containsKey('last_read_chap_id')) {
      context.handle(
        _lastReadChapIdMeta,
        lastReadChapId.isAcceptableOrUnknown(
          data['last_read_chap_id']!,
          _lastReadChapIdMeta,
        ),
      );
    }
    if (data.containsKey('is_fav')) {
      context.handle(
        _isFavMeta,
        isFav.isAcceptableOrUnknown(data['is_fav']!, _isFavMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('last_read_at')) {
      context.handle(
        _lastReadAtMeta,
        lastReadAt.isAcceptableOrUnknown(
          data['last_read_at']!,
          _lastReadAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastReadAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {NCId};
  @override
  NCTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NCTableData(
      NCId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}n_c_id'],
      )!,
      NCInfoPageLink: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}n_c_info_page_link'],
      )!,
      thumbnail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      scrapperId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scrapper_id'],
      )!,
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      tags: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags'],
      ),
      lastReadChapId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_read_chap_id'],
      ),
      scrapperNCType: $NCTableTable.$converterscrapperNCType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}scrapper_n_c_type'],
        )!,
      ),
      status: $NCTableTable.$converterstatusn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        ),
      ),
      isFav: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_fav'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      lastReadAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_read_at'],
      )!,
    );
  }

  @override
  $NCTableTable createAlias(String alias) {
    return $NCTableTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MainNCTypes, String, String>
  $converterscrapperNCType = const EnumNameConverter<MainNCTypes>(
    MainNCTypes.values,
  );
  static JsonTypeConverter2<NCStatus, String, String> $converterstatus =
      const EnumNameConverter<NCStatus>(NCStatus.values);
  static JsonTypeConverter2<NCStatus?, String?, String?> $converterstatusn =
      JsonTypeConverter2.asNullable($converterstatus);
}

class NCTableData extends DataClass implements Insertable<NCTableData> {
  final String NCId;
  final String NCInfoPageLink;
  final String thumbnail;
  final String title;
  final String description;
  final String scrapperId;
  final String? author;
  final String? tags;
  final String? lastReadChapId;
  final MainNCTypes scrapperNCType;
  final NCStatus? status;
  final bool isFav;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime lastReadAt;
  const NCTableData({
    required this.NCId,
    required this.NCInfoPageLink,
    required this.thumbnail,
    required this.title,
    required this.description,
    required this.scrapperId,
    this.author,
    this.tags,
    this.lastReadChapId,
    required this.scrapperNCType,
    this.status,
    required this.isFav,
    required this.createdAt,
    required this.updatedAt,
    required this.lastReadAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['n_c_id'] = Variable<String>(NCId);
    map['n_c_info_page_link'] = Variable<String>(NCInfoPageLink);
    map['thumbnail'] = Variable<String>(thumbnail);
    map['title'] = Variable<String>(title);
    map['description'] = Variable<String>(description);
    map['scrapper_id'] = Variable<String>(scrapperId);
    if (!nullToAbsent || author != null) {
      map['author'] = Variable<String>(author);
    }
    if (!nullToAbsent || tags != null) {
      map['tags'] = Variable<String>(tags);
    }
    if (!nullToAbsent || lastReadChapId != null) {
      map['last_read_chap_id'] = Variable<String>(lastReadChapId);
    }
    {
      map['scrapper_n_c_type'] = Variable<String>(
        $NCTableTable.$converterscrapperNCType.toSql(scrapperNCType),
      );
    }
    if (!nullToAbsent || status != null) {
      map['status'] = Variable<String>(
        $NCTableTable.$converterstatusn.toSql(status),
      );
    }
    map['is_fav'] = Variable<bool>(isFav);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['last_read_at'] = Variable<DateTime>(lastReadAt);
    return map;
  }

  NCTableCompanion toCompanion(bool nullToAbsent) {
    return NCTableCompanion(
      NCId: Value(NCId),
      NCInfoPageLink: Value(NCInfoPageLink),
      thumbnail: Value(thumbnail),
      title: Value(title),
      description: Value(description),
      scrapperId: Value(scrapperId),
      author: author == null && nullToAbsent
          ? const Value.absent()
          : Value(author),
      tags: tags == null && nullToAbsent ? const Value.absent() : Value(tags),
      lastReadChapId: lastReadChapId == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReadChapId),
      scrapperNCType: Value(scrapperNCType),
      status: status == null && nullToAbsent
          ? const Value.absent()
          : Value(status),
      isFav: Value(isFav),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      lastReadAt: Value(lastReadAt),
    );
  }

  factory NCTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NCTableData(
      NCId: serializer.fromJson<String>(json['NCId']),
      NCInfoPageLink: serializer.fromJson<String>(json['NCInfoPageLink']),
      thumbnail: serializer.fromJson<String>(json['thumbnail']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String>(json['description']),
      scrapperId: serializer.fromJson<String>(json['scrapperId']),
      author: serializer.fromJson<String?>(json['author']),
      tags: serializer.fromJson<String?>(json['tags']),
      lastReadChapId: serializer.fromJson<String?>(json['lastReadChapId']),
      scrapperNCType: $NCTableTable.$converterscrapperNCType.fromJson(
        serializer.fromJson<String>(json['scrapperNCType']),
      ),
      status: $NCTableTable.$converterstatusn.fromJson(
        serializer.fromJson<String?>(json['status']),
      ),
      isFav: serializer.fromJson<bool>(json['isFav']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      lastReadAt: serializer.fromJson<DateTime>(json['lastReadAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'NCId': serializer.toJson<String>(NCId),
      'NCInfoPageLink': serializer.toJson<String>(NCInfoPageLink),
      'thumbnail': serializer.toJson<String>(thumbnail),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String>(description),
      'scrapperId': serializer.toJson<String>(scrapperId),
      'author': serializer.toJson<String?>(author),
      'tags': serializer.toJson<String?>(tags),
      'lastReadChapId': serializer.toJson<String?>(lastReadChapId),
      'scrapperNCType': serializer.toJson<String>(
        $NCTableTable.$converterscrapperNCType.toJson(scrapperNCType),
      ),
      'status': serializer.toJson<String?>(
        $NCTableTable.$converterstatusn.toJson(status),
      ),
      'isFav': serializer.toJson<bool>(isFav),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'lastReadAt': serializer.toJson<DateTime>(lastReadAt),
    };
  }

  NCTableData copyWith({
    String? NCId,
    String? NCInfoPageLink,
    String? thumbnail,
    String? title,
    String? description,
    String? scrapperId,
    Value<String?> author = const Value.absent(),
    Value<String?> tags = const Value.absent(),
    Value<String?> lastReadChapId = const Value.absent(),
    MainNCTypes? scrapperNCType,
    Value<NCStatus?> status = const Value.absent(),
    bool? isFav,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastReadAt,
  }) => NCTableData(
    NCId: NCId ?? this.NCId,
    NCInfoPageLink: NCInfoPageLink ?? this.NCInfoPageLink,
    thumbnail: thumbnail ?? this.thumbnail,
    title: title ?? this.title,
    description: description ?? this.description,
    scrapperId: scrapperId ?? this.scrapperId,
    author: author.present ? author.value : this.author,
    tags: tags.present ? tags.value : this.tags,
    lastReadChapId: lastReadChapId.present
        ? lastReadChapId.value
        : this.lastReadChapId,
    scrapperNCType: scrapperNCType ?? this.scrapperNCType,
    status: status.present ? status.value : this.status,
    isFav: isFav ?? this.isFav,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    lastReadAt: lastReadAt ?? this.lastReadAt,
  );
  NCTableData copyWithCompanion(NCTableCompanion data) {
    return NCTableData(
      NCId: data.NCId.present ? data.NCId.value : this.NCId,
      NCInfoPageLink: data.NCInfoPageLink.present
          ? data.NCInfoPageLink.value
          : this.NCInfoPageLink,
      thumbnail: data.thumbnail.present ? data.thumbnail.value : this.thumbnail,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      scrapperId: data.scrapperId.present
          ? data.scrapperId.value
          : this.scrapperId,
      author: data.author.present ? data.author.value : this.author,
      tags: data.tags.present ? data.tags.value : this.tags,
      lastReadChapId: data.lastReadChapId.present
          ? data.lastReadChapId.value
          : this.lastReadChapId,
      scrapperNCType: data.scrapperNCType.present
          ? data.scrapperNCType.value
          : this.scrapperNCType,
      status: data.status.present ? data.status.value : this.status,
      isFav: data.isFav.present ? data.isFav.value : this.isFav,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      lastReadAt: data.lastReadAt.present
          ? data.lastReadAt.value
          : this.lastReadAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NCTableData(')
          ..write('NCId: $NCId, ')
          ..write('NCInfoPageLink: $NCInfoPageLink, ')
          ..write('thumbnail: $thumbnail, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('scrapperId: $scrapperId, ')
          ..write('author: $author, ')
          ..write('tags: $tags, ')
          ..write('lastReadChapId: $lastReadChapId, ')
          ..write('scrapperNCType: $scrapperNCType, ')
          ..write('status: $status, ')
          ..write('isFav: $isFav, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastReadAt: $lastReadAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    NCId,
    NCInfoPageLink,
    thumbnail,
    title,
    description,
    scrapperId,
    author,
    tags,
    lastReadChapId,
    scrapperNCType,
    status,
    isFav,
    createdAt,
    updatedAt,
    lastReadAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NCTableData &&
          other.NCId == this.NCId &&
          other.NCInfoPageLink == this.NCInfoPageLink &&
          other.thumbnail == this.thumbnail &&
          other.title == this.title &&
          other.description == this.description &&
          other.scrapperId == this.scrapperId &&
          other.author == this.author &&
          other.tags == this.tags &&
          other.lastReadChapId == this.lastReadChapId &&
          other.scrapperNCType == this.scrapperNCType &&
          other.status == this.status &&
          other.isFav == this.isFav &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.lastReadAt == this.lastReadAt);
}

class NCTableCompanion extends UpdateCompanion<NCTableData> {
  final Value<String> NCId;
  final Value<String> NCInfoPageLink;
  final Value<String> thumbnail;
  final Value<String> title;
  final Value<String> description;
  final Value<String> scrapperId;
  final Value<String?> author;
  final Value<String?> tags;
  final Value<String?> lastReadChapId;
  final Value<MainNCTypes> scrapperNCType;
  final Value<NCStatus?> status;
  final Value<bool> isFav;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime> lastReadAt;
  final Value<int> rowid;
  const NCTableCompanion({
    this.NCId = const Value.absent(),
    this.NCInfoPageLink = const Value.absent(),
    this.thumbnail = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.scrapperId = const Value.absent(),
    this.author = const Value.absent(),
    this.tags = const Value.absent(),
    this.lastReadChapId = const Value.absent(),
    this.scrapperNCType = const Value.absent(),
    this.status = const Value.absent(),
    this.isFav = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.lastReadAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NCTableCompanion.insert({
    required String NCId,
    required String NCInfoPageLink,
    required String thumbnail,
    required String title,
    required String description,
    required String scrapperId,
    this.author = const Value.absent(),
    this.tags = const Value.absent(),
    this.lastReadChapId = const Value.absent(),
    required MainNCTypes scrapperNCType,
    this.status = const Value.absent(),
    this.isFav = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    required DateTime lastReadAt,
    this.rowid = const Value.absent(),
  }) : NCId = Value(NCId),
       NCInfoPageLink = Value(NCInfoPageLink),
       thumbnail = Value(thumbnail),
       title = Value(title),
       description = Value(description),
       scrapperId = Value(scrapperId),
       scrapperNCType = Value(scrapperNCType),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       lastReadAt = Value(lastReadAt);
  static Insertable<NCTableData> custom({
    Expression<String>? NCId,
    Expression<String>? NCInfoPageLink,
    Expression<String>? thumbnail,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? scrapperId,
    Expression<String>? author,
    Expression<String>? tags,
    Expression<String>? lastReadChapId,
    Expression<String>? scrapperNCType,
    Expression<String>? status,
    Expression<bool>? isFav,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? lastReadAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (NCId != null) 'n_c_id': NCId,
      if (NCInfoPageLink != null) 'n_c_info_page_link': NCInfoPageLink,
      if (thumbnail != null) 'thumbnail': thumbnail,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (scrapperId != null) 'scrapper_id': scrapperId,
      if (author != null) 'author': author,
      if (tags != null) 'tags': tags,
      if (lastReadChapId != null) 'last_read_chap_id': lastReadChapId,
      if (scrapperNCType != null) 'scrapper_n_c_type': scrapperNCType,
      if (status != null) 'status': status,
      if (isFav != null) 'is_fav': isFav,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (lastReadAt != null) 'last_read_at': lastReadAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NCTableCompanion copyWith({
    Value<String>? NCId,
    Value<String>? NCInfoPageLink,
    Value<String>? thumbnail,
    Value<String>? title,
    Value<String>? description,
    Value<String>? scrapperId,
    Value<String?>? author,
    Value<String?>? tags,
    Value<String?>? lastReadChapId,
    Value<MainNCTypes>? scrapperNCType,
    Value<NCStatus?>? status,
    Value<bool>? isFav,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime>? lastReadAt,
    Value<int>? rowid,
  }) {
    return NCTableCompanion(
      NCId: NCId ?? this.NCId,
      NCInfoPageLink: NCInfoPageLink ?? this.NCInfoPageLink,
      thumbnail: thumbnail ?? this.thumbnail,
      title: title ?? this.title,
      description: description ?? this.description,
      scrapperId: scrapperId ?? this.scrapperId,
      author: author ?? this.author,
      tags: tags ?? this.tags,
      lastReadChapId: lastReadChapId ?? this.lastReadChapId,
      scrapperNCType: scrapperNCType ?? this.scrapperNCType,
      status: status ?? this.status,
      isFav: isFav ?? this.isFav,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastReadAt: lastReadAt ?? this.lastReadAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (NCId.present) {
      map['n_c_id'] = Variable<String>(NCId.value);
    }
    if (NCInfoPageLink.present) {
      map['n_c_info_page_link'] = Variable<String>(NCInfoPageLink.value);
    }
    if (thumbnail.present) {
      map['thumbnail'] = Variable<String>(thumbnail.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (scrapperId.present) {
      map['scrapper_id'] = Variable<String>(scrapperId.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(tags.value);
    }
    if (lastReadChapId.present) {
      map['last_read_chap_id'] = Variable<String>(lastReadChapId.value);
    }
    if (scrapperNCType.present) {
      map['scrapper_n_c_type'] = Variable<String>(
        $NCTableTable.$converterscrapperNCType.toSql(scrapperNCType.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $NCTableTable.$converterstatusn.toSql(status.value),
      );
    }
    if (isFav.present) {
      map['is_fav'] = Variable<bool>(isFav.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (lastReadAt.present) {
      map['last_read_at'] = Variable<DateTime>(lastReadAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NCTableCompanion(')
          ..write('NCId: $NCId, ')
          ..write('NCInfoPageLink: $NCInfoPageLink, ')
          ..write('thumbnail: $thumbnail, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('scrapperId: $scrapperId, ')
          ..write('author: $author, ')
          ..write('tags: $tags, ')
          ..write('lastReadChapId: $lastReadChapId, ')
          ..write('scrapperNCType: $scrapperNCType, ')
          ..write('status: $status, ')
          ..write('isFav: $isFav, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastReadAt: $lastReadAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChapTableTable extends ChapTable
    with TableInfo<$ChapTableTable, ChapTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChapTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _NCIdMeta = const VerificationMeta('NCId');
  @override
  late final GeneratedColumn<String> NCId = GeneratedColumn<String>(
    'n_c_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL REFERENCES n_c_table(n_c_id) ON DELETE CASCADE ON UPDATE CASCADE',
  );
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
  static const VerificationMeta _chapNameMeta = const VerificationMeta(
    'chapName',
  );
  @override
  late final GeneratedColumn<String> chapName = GeneratedColumn<String>(
    'chap_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapIdMeta = const VerificationMeta('chapId');
  @override
  late final GeneratedColumn<String> chapId = GeneratedColumn<String>(
    'chap_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scrapperIdMeta = const VerificationMeta(
    'scrapperId',
  );
  @override
  late final GeneratedColumn<String> scrapperId = GeneratedColumn<String>(
    'scrapper_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _providerNameMeta = const VerificationMeta(
    'providerName',
  );
  @override
  late final GeneratedColumn<String> providerName = GeneratedColumn<String>(
    'provider_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MainNCTypes, String>
  scrapperNCType = GeneratedColumn<String>(
    'scrapper_n_c_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<MainNCTypes>($ChapTableTable.$converterscrapperNCType);
  static const VerificationMeta _chapSortNumMeta = const VerificationMeta(
    'chapSortNum',
  );
  @override
  late final GeneratedColumn<int> chapSortNum = GeneratedColumn<int>(
    'chap_sort_num',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<int> progress = GeneratedColumn<int>(
    'progress',
    aliasedName,
    false,
    check: () => ComparableExpr(progress).isBetweenValues(0, 100),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDownloadedMeta = const VerificationMeta(
    'isDownloaded',
  );
  @override
  late final GeneratedColumn<bool> isDownloaded = GeneratedColumn<bool>(
    'is_downloaded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_downloaded" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _releaseDateMeta = const VerificationMeta(
    'releaseDate',
  );
  @override
  late final GeneratedColumn<DateTime> releaseDate = GeneratedColumn<DateTime>(
    'release_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    NCId,
    chapUrl,
    chapName,
    chapId,
    scrapperId,
    providerName,
    scrapperNCType,
    chapSortNum,
    progress,
    isDownloaded,
    releaseDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chap_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChapTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('n_c_id')) {
      context.handle(
        _NCIdMeta,
        NCId.isAcceptableOrUnknown(data['n_c_id']!, _NCIdMeta),
      );
    } else if (isInserting) {
      context.missing(_NCIdMeta);
    }
    if (data.containsKey('chap_url')) {
      context.handle(
        _chapUrlMeta,
        chapUrl.isAcceptableOrUnknown(data['chap_url']!, _chapUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_chapUrlMeta);
    }
    if (data.containsKey('chap_name')) {
      context.handle(
        _chapNameMeta,
        chapName.isAcceptableOrUnknown(data['chap_name']!, _chapNameMeta),
      );
    } else if (isInserting) {
      context.missing(_chapNameMeta);
    }
    if (data.containsKey('chap_id')) {
      context.handle(
        _chapIdMeta,
        chapId.isAcceptableOrUnknown(data['chap_id']!, _chapIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chapIdMeta);
    }
    if (data.containsKey('scrapper_id')) {
      context.handle(
        _scrapperIdMeta,
        scrapperId.isAcceptableOrUnknown(data['scrapper_id']!, _scrapperIdMeta),
      );
    } else if (isInserting) {
      context.missing(_scrapperIdMeta);
    }
    if (data.containsKey('provider_name')) {
      context.handle(
        _providerNameMeta,
        providerName.isAcceptableOrUnknown(
          data['provider_name']!,
          _providerNameMeta,
        ),
      );
    }
    if (data.containsKey('chap_sort_num')) {
      context.handle(
        _chapSortNumMeta,
        chapSortNum.isAcceptableOrUnknown(
          data['chap_sort_num']!,
          _chapSortNumMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_chapSortNumMeta);
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    } else if (isInserting) {
      context.missing(_progressMeta);
    }
    if (data.containsKey('is_downloaded')) {
      context.handle(
        _isDownloadedMeta,
        isDownloaded.isAcceptableOrUnknown(
          data['is_downloaded']!,
          _isDownloadedMeta,
        ),
      );
    }
    if (data.containsKey('release_date')) {
      context.handle(
        _releaseDateMeta,
        releaseDate.isAcceptableOrUnknown(
          data['release_date']!,
          _releaseDateMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {chapId};
  @override
  ChapTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChapTableData(
      NCId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}n_c_id'],
      )!,
      chapUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chap_url'],
      )!,
      chapName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chap_name'],
      )!,
      chapId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}chap_id'],
      )!,
      scrapperId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scrapper_id'],
      )!,
      providerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_name'],
      ),
      scrapperNCType: $ChapTableTable.$converterscrapperNCType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}scrapper_n_c_type'],
        )!,
      ),
      chapSortNum: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chap_sort_num'],
      )!,
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}progress'],
      )!,
      isDownloaded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_downloaded'],
      )!,
      releaseDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}release_date'],
      ),
    );
  }

  @override
  $ChapTableTable createAlias(String alias) {
    return $ChapTableTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MainNCTypes, String, String>
  $converterscrapperNCType = const EnumNameConverter<MainNCTypes>(
    MainNCTypes.values,
  );
}

class ChapTableData extends DataClass implements Insertable<ChapTableData> {
  final String NCId;
  final String chapUrl;
  final String chapName;
  final String chapId;
  final String scrapperId;
  final String? providerName;
  final MainNCTypes scrapperNCType;
  final int chapSortNum;
  final int progress;
  final bool isDownloaded;
  final DateTime? releaseDate;
  const ChapTableData({
    required this.NCId,
    required this.chapUrl,
    required this.chapName,
    required this.chapId,
    required this.scrapperId,
    this.providerName,
    required this.scrapperNCType,
    required this.chapSortNum,
    required this.progress,
    required this.isDownloaded,
    this.releaseDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['n_c_id'] = Variable<String>(NCId);
    map['chap_url'] = Variable<String>(chapUrl);
    map['chap_name'] = Variable<String>(chapName);
    map['chap_id'] = Variable<String>(chapId);
    map['scrapper_id'] = Variable<String>(scrapperId);
    if (!nullToAbsent || providerName != null) {
      map['provider_name'] = Variable<String>(providerName);
    }
    {
      map['scrapper_n_c_type'] = Variable<String>(
        $ChapTableTable.$converterscrapperNCType.toSql(scrapperNCType),
      );
    }
    map['chap_sort_num'] = Variable<int>(chapSortNum);
    map['progress'] = Variable<int>(progress);
    map['is_downloaded'] = Variable<bool>(isDownloaded);
    if (!nullToAbsent || releaseDate != null) {
      map['release_date'] = Variable<DateTime>(releaseDate);
    }
    return map;
  }

  ChapTableCompanion toCompanion(bool nullToAbsent) {
    return ChapTableCompanion(
      NCId: Value(NCId),
      chapUrl: Value(chapUrl),
      chapName: Value(chapName),
      chapId: Value(chapId),
      scrapperId: Value(scrapperId),
      providerName: providerName == null && nullToAbsent
          ? const Value.absent()
          : Value(providerName),
      scrapperNCType: Value(scrapperNCType),
      chapSortNum: Value(chapSortNum),
      progress: Value(progress),
      isDownloaded: Value(isDownloaded),
      releaseDate: releaseDate == null && nullToAbsent
          ? const Value.absent()
          : Value(releaseDate),
    );
  }

  factory ChapTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChapTableData(
      NCId: serializer.fromJson<String>(json['NCId']),
      chapUrl: serializer.fromJson<String>(json['chapUrl']),
      chapName: serializer.fromJson<String>(json['chapName']),
      chapId: serializer.fromJson<String>(json['chapId']),
      scrapperId: serializer.fromJson<String>(json['scrapperId']),
      providerName: serializer.fromJson<String?>(json['providerName']),
      scrapperNCType: $ChapTableTable.$converterscrapperNCType.fromJson(
        serializer.fromJson<String>(json['scrapperNCType']),
      ),
      chapSortNum: serializer.fromJson<int>(json['chapSortNum']),
      progress: serializer.fromJson<int>(json['progress']),
      isDownloaded: serializer.fromJson<bool>(json['isDownloaded']),
      releaseDate: serializer.fromJson<DateTime?>(json['releaseDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'NCId': serializer.toJson<String>(NCId),
      'chapUrl': serializer.toJson<String>(chapUrl),
      'chapName': serializer.toJson<String>(chapName),
      'chapId': serializer.toJson<String>(chapId),
      'scrapperId': serializer.toJson<String>(scrapperId),
      'providerName': serializer.toJson<String?>(providerName),
      'scrapperNCType': serializer.toJson<String>(
        $ChapTableTable.$converterscrapperNCType.toJson(scrapperNCType),
      ),
      'chapSortNum': serializer.toJson<int>(chapSortNum),
      'progress': serializer.toJson<int>(progress),
      'isDownloaded': serializer.toJson<bool>(isDownloaded),
      'releaseDate': serializer.toJson<DateTime?>(releaseDate),
    };
  }

  ChapTableData copyWith({
    String? NCId,
    String? chapUrl,
    String? chapName,
    String? chapId,
    String? scrapperId,
    Value<String?> providerName = const Value.absent(),
    MainNCTypes? scrapperNCType,
    int? chapSortNum,
    int? progress,
    bool? isDownloaded,
    Value<DateTime?> releaseDate = const Value.absent(),
  }) => ChapTableData(
    NCId: NCId ?? this.NCId,
    chapUrl: chapUrl ?? this.chapUrl,
    chapName: chapName ?? this.chapName,
    chapId: chapId ?? this.chapId,
    scrapperId: scrapperId ?? this.scrapperId,
    providerName: providerName.present ? providerName.value : this.providerName,
    scrapperNCType: scrapperNCType ?? this.scrapperNCType,
    chapSortNum: chapSortNum ?? this.chapSortNum,
    progress: progress ?? this.progress,
    isDownloaded: isDownloaded ?? this.isDownloaded,
    releaseDate: releaseDate.present ? releaseDate.value : this.releaseDate,
  );
  ChapTableData copyWithCompanion(ChapTableCompanion data) {
    return ChapTableData(
      NCId: data.NCId.present ? data.NCId.value : this.NCId,
      chapUrl: data.chapUrl.present ? data.chapUrl.value : this.chapUrl,
      chapName: data.chapName.present ? data.chapName.value : this.chapName,
      chapId: data.chapId.present ? data.chapId.value : this.chapId,
      scrapperId: data.scrapperId.present
          ? data.scrapperId.value
          : this.scrapperId,
      providerName: data.providerName.present
          ? data.providerName.value
          : this.providerName,
      scrapperNCType: data.scrapperNCType.present
          ? data.scrapperNCType.value
          : this.scrapperNCType,
      chapSortNum: data.chapSortNum.present
          ? data.chapSortNum.value
          : this.chapSortNum,
      progress: data.progress.present ? data.progress.value : this.progress,
      isDownloaded: data.isDownloaded.present
          ? data.isDownloaded.value
          : this.isDownloaded,
      releaseDate: data.releaseDate.present
          ? data.releaseDate.value
          : this.releaseDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChapTableData(')
          ..write('NCId: $NCId, ')
          ..write('chapUrl: $chapUrl, ')
          ..write('chapName: $chapName, ')
          ..write('chapId: $chapId, ')
          ..write('scrapperId: $scrapperId, ')
          ..write('providerName: $providerName, ')
          ..write('scrapperNCType: $scrapperNCType, ')
          ..write('chapSortNum: $chapSortNum, ')
          ..write('progress: $progress, ')
          ..write('isDownloaded: $isDownloaded, ')
          ..write('releaseDate: $releaseDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    NCId,
    chapUrl,
    chapName,
    chapId,
    scrapperId,
    providerName,
    scrapperNCType,
    chapSortNum,
    progress,
    isDownloaded,
    releaseDate,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChapTableData &&
          other.NCId == this.NCId &&
          other.chapUrl == this.chapUrl &&
          other.chapName == this.chapName &&
          other.chapId == this.chapId &&
          other.scrapperId == this.scrapperId &&
          other.providerName == this.providerName &&
          other.scrapperNCType == this.scrapperNCType &&
          other.chapSortNum == this.chapSortNum &&
          other.progress == this.progress &&
          other.isDownloaded == this.isDownloaded &&
          other.releaseDate == this.releaseDate);
}

class ChapTableCompanion extends UpdateCompanion<ChapTableData> {
  final Value<String> NCId;
  final Value<String> chapUrl;
  final Value<String> chapName;
  final Value<String> chapId;
  final Value<String> scrapperId;
  final Value<String?> providerName;
  final Value<MainNCTypes> scrapperNCType;
  final Value<int> chapSortNum;
  final Value<int> progress;
  final Value<bool> isDownloaded;
  final Value<DateTime?> releaseDate;
  final Value<int> rowid;
  const ChapTableCompanion({
    this.NCId = const Value.absent(),
    this.chapUrl = const Value.absent(),
    this.chapName = const Value.absent(),
    this.chapId = const Value.absent(),
    this.scrapperId = const Value.absent(),
    this.providerName = const Value.absent(),
    this.scrapperNCType = const Value.absent(),
    this.chapSortNum = const Value.absent(),
    this.progress = const Value.absent(),
    this.isDownloaded = const Value.absent(),
    this.releaseDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChapTableCompanion.insert({
    required String NCId,
    required String chapUrl,
    required String chapName,
    required String chapId,
    required String scrapperId,
    this.providerName = const Value.absent(),
    required MainNCTypes scrapperNCType,
    required int chapSortNum,
    required int progress,
    this.isDownloaded = const Value.absent(),
    this.releaseDate = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : NCId = Value(NCId),
       chapUrl = Value(chapUrl),
       chapName = Value(chapName),
       chapId = Value(chapId),
       scrapperId = Value(scrapperId),
       scrapperNCType = Value(scrapperNCType),
       chapSortNum = Value(chapSortNum),
       progress = Value(progress);
  static Insertable<ChapTableData> custom({
    Expression<String>? NCId,
    Expression<String>? chapUrl,
    Expression<String>? chapName,
    Expression<String>? chapId,
    Expression<String>? scrapperId,
    Expression<String>? providerName,
    Expression<String>? scrapperNCType,
    Expression<int>? chapSortNum,
    Expression<int>? progress,
    Expression<bool>? isDownloaded,
    Expression<DateTime>? releaseDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (NCId != null) 'n_c_id': NCId,
      if (chapUrl != null) 'chap_url': chapUrl,
      if (chapName != null) 'chap_name': chapName,
      if (chapId != null) 'chap_id': chapId,
      if (scrapperId != null) 'scrapper_id': scrapperId,
      if (providerName != null) 'provider_name': providerName,
      if (scrapperNCType != null) 'scrapper_n_c_type': scrapperNCType,
      if (chapSortNum != null) 'chap_sort_num': chapSortNum,
      if (progress != null) 'progress': progress,
      if (isDownloaded != null) 'is_downloaded': isDownloaded,
      if (releaseDate != null) 'release_date': releaseDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChapTableCompanion copyWith({
    Value<String>? NCId,
    Value<String>? chapUrl,
    Value<String>? chapName,
    Value<String>? chapId,
    Value<String>? scrapperId,
    Value<String?>? providerName,
    Value<MainNCTypes>? scrapperNCType,
    Value<int>? chapSortNum,
    Value<int>? progress,
    Value<bool>? isDownloaded,
    Value<DateTime?>? releaseDate,
    Value<int>? rowid,
  }) {
    return ChapTableCompanion(
      NCId: NCId ?? this.NCId,
      chapUrl: chapUrl ?? this.chapUrl,
      chapName: chapName ?? this.chapName,
      chapId: chapId ?? this.chapId,
      scrapperId: scrapperId ?? this.scrapperId,
      providerName: providerName ?? this.providerName,
      scrapperNCType: scrapperNCType ?? this.scrapperNCType,
      chapSortNum: chapSortNum ?? this.chapSortNum,
      progress: progress ?? this.progress,
      isDownloaded: isDownloaded ?? this.isDownloaded,
      releaseDate: releaseDate ?? this.releaseDate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (NCId.present) {
      map['n_c_id'] = Variable<String>(NCId.value);
    }
    if (chapUrl.present) {
      map['chap_url'] = Variable<String>(chapUrl.value);
    }
    if (chapName.present) {
      map['chap_name'] = Variable<String>(chapName.value);
    }
    if (chapId.present) {
      map['chap_id'] = Variable<String>(chapId.value);
    }
    if (scrapperId.present) {
      map['scrapper_id'] = Variable<String>(scrapperId.value);
    }
    if (providerName.present) {
      map['provider_name'] = Variable<String>(providerName.value);
    }
    if (scrapperNCType.present) {
      map['scrapper_n_c_type'] = Variable<String>(
        $ChapTableTable.$converterscrapperNCType.toSql(scrapperNCType.value),
      );
    }
    if (chapSortNum.present) {
      map['chap_sort_num'] = Variable<int>(chapSortNum.value);
    }
    if (progress.present) {
      map['progress'] = Variable<int>(progress.value);
    }
    if (isDownloaded.present) {
      map['is_downloaded'] = Variable<bool>(isDownloaded.value);
    }
    if (releaseDate.present) {
      map['release_date'] = Variable<DateTime>(releaseDate.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChapTableCompanion(')
          ..write('NCId: $NCId, ')
          ..write('chapUrl: $chapUrl, ')
          ..write('chapName: $chapName, ')
          ..write('chapId: $chapId, ')
          ..write('scrapperId: $scrapperId, ')
          ..write('providerName: $providerName, ')
          ..write('scrapperNCType: $scrapperNCType, ')
          ..write('chapSortNum: $chapSortNum, ')
          ..write('progress: $progress, ')
          ..write('isDownloaded: $isDownloaded, ')
          ..write('releaseDate: $releaseDate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UpdateNCTableTable extends UpdateNCTable
    with TableInfo<$UpdateNCTableTable, UpdateNCTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UpdateNCTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _NCIdMeta = const VerificationMeta('NCId');
  @override
  late final GeneratedColumn<String> NCId = GeneratedColumn<String>(
    'n_c_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _NCInfoPageLinkMeta = const VerificationMeta(
    'NCInfoPageLink',
  );
  @override
  late final GeneratedColumn<String> NCInfoPageLink = GeneratedColumn<String>(
    'n_c_info_page_link',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _thumbnailMeta = const VerificationMeta(
    'thumbnail',
  );
  @override
  late final GeneratedColumn<String> thumbnail = GeneratedColumn<String>(
    'thumbnail',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scrapperIdMeta = const VerificationMeta(
    'scrapperId',
  );
  @override
  late final GeneratedColumn<String> scrapperId = GeneratedColumn<String>(
    'scrapper_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MainNCTypes, String>
  scrapperNCType = GeneratedColumn<String>(
    'scrapper_n_c_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<MainNCTypes>($UpdateNCTableTable.$converterscrapperNCType);
  @override
  late final GeneratedColumnWithTypeConverter<List<UpdateChapObj>, String>
  newChapList =
      GeneratedColumn<String>(
        'new_chap_list',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<UpdateChapObj>>(
        $UpdateNCTableTable.$converternewChapList,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    position,
    NCId,
    NCInfoPageLink,
    thumbnail,
    title,
    scrapperId,
    scrapperNCType,
    newChapList,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'update_n_c_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<UpdateNCTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('n_c_id')) {
      context.handle(
        _NCIdMeta,
        NCId.isAcceptableOrUnknown(data['n_c_id']!, _NCIdMeta),
      );
    } else if (isInserting) {
      context.missing(_NCIdMeta);
    }
    if (data.containsKey('n_c_info_page_link')) {
      context.handle(
        _NCInfoPageLinkMeta,
        NCInfoPageLink.isAcceptableOrUnknown(
          data['n_c_info_page_link']!,
          _NCInfoPageLinkMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_NCInfoPageLinkMeta);
    }
    if (data.containsKey('thumbnail')) {
      context.handle(
        _thumbnailMeta,
        thumbnail.isAcceptableOrUnknown(data['thumbnail']!, _thumbnailMeta),
      );
    } else if (isInserting) {
      context.missing(_thumbnailMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('scrapper_id')) {
      context.handle(
        _scrapperIdMeta,
        scrapperId.isAcceptableOrUnknown(data['scrapper_id']!, _scrapperIdMeta),
      );
    } else if (isInserting) {
      context.missing(_scrapperIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {NCId};
  @override
  UpdateNCTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UpdateNCTableData(
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      NCId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}n_c_id'],
      )!,
      NCInfoPageLink: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}n_c_info_page_link'],
      )!,
      thumbnail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      scrapperId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scrapper_id'],
      )!,
      scrapperNCType: $UpdateNCTableTable.$converterscrapperNCType.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}scrapper_n_c_type'],
        )!,
      ),
      newChapList: $UpdateNCTableTable.$converternewChapList.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}new_chap_list'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $UpdateNCTableTable createAlias(String alias) {
    return $UpdateNCTableTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MainNCTypes, String, String>
  $converterscrapperNCType = const EnumNameConverter<MainNCTypes>(
    MainNCTypes.values,
  );
  static TypeConverter<List<UpdateChapObj>, String> $converternewChapList =
      ListConverter<UpdateChapObj>(
        fromJson: (json) => UpdateChapObj.fromJson(json),
        toJson: (UpdateChapObj value) => value.toJson(),
      );
}

class UpdateNCTableData extends DataClass
    implements Insertable<UpdateNCTableData> {
  final int position;
  final String NCId;
  final String NCInfoPageLink;
  final String thumbnail;
  final String title;
  final String scrapperId;
  final MainNCTypes scrapperNCType;
  final List<UpdateChapObj> newChapList;
  final DateTime createdAt;
  const UpdateNCTableData({
    required this.position,
    required this.NCId,
    required this.NCInfoPageLink,
    required this.thumbnail,
    required this.title,
    required this.scrapperId,
    required this.scrapperNCType,
    required this.newChapList,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['position'] = Variable<int>(position);
    map['n_c_id'] = Variable<String>(NCId);
    map['n_c_info_page_link'] = Variable<String>(NCInfoPageLink);
    map['thumbnail'] = Variable<String>(thumbnail);
    map['title'] = Variable<String>(title);
    map['scrapper_id'] = Variable<String>(scrapperId);
    {
      map['scrapper_n_c_type'] = Variable<String>(
        $UpdateNCTableTable.$converterscrapperNCType.toSql(scrapperNCType),
      );
    }
    {
      map['new_chap_list'] = Variable<String>(
        $UpdateNCTableTable.$converternewChapList.toSql(newChapList),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  UpdateNCTableCompanion toCompanion(bool nullToAbsent) {
    return UpdateNCTableCompanion(
      position: Value(position),
      NCId: Value(NCId),
      NCInfoPageLink: Value(NCInfoPageLink),
      thumbnail: Value(thumbnail),
      title: Value(title),
      scrapperId: Value(scrapperId),
      scrapperNCType: Value(scrapperNCType),
      newChapList: Value(newChapList),
      createdAt: Value(createdAt),
    );
  }

  factory UpdateNCTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UpdateNCTableData(
      position: serializer.fromJson<int>(json['position']),
      NCId: serializer.fromJson<String>(json['NCId']),
      NCInfoPageLink: serializer.fromJson<String>(json['NCInfoPageLink']),
      thumbnail: serializer.fromJson<String>(json['thumbnail']),
      title: serializer.fromJson<String>(json['title']),
      scrapperId: serializer.fromJson<String>(json['scrapperId']),
      scrapperNCType: $UpdateNCTableTable.$converterscrapperNCType.fromJson(
        serializer.fromJson<String>(json['scrapperNCType']),
      ),
      newChapList: serializer.fromJson<List<UpdateChapObj>>(
        json['newChapList'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'position': serializer.toJson<int>(position),
      'NCId': serializer.toJson<String>(NCId),
      'NCInfoPageLink': serializer.toJson<String>(NCInfoPageLink),
      'thumbnail': serializer.toJson<String>(thumbnail),
      'title': serializer.toJson<String>(title),
      'scrapperId': serializer.toJson<String>(scrapperId),
      'scrapperNCType': serializer.toJson<String>(
        $UpdateNCTableTable.$converterscrapperNCType.toJson(scrapperNCType),
      ),
      'newChapList': serializer.toJson<List<UpdateChapObj>>(newChapList),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  UpdateNCTableData copyWith({
    int? position,
    String? NCId,
    String? NCInfoPageLink,
    String? thumbnail,
    String? title,
    String? scrapperId,
    MainNCTypes? scrapperNCType,
    List<UpdateChapObj>? newChapList,
    DateTime? createdAt,
  }) => UpdateNCTableData(
    position: position ?? this.position,
    NCId: NCId ?? this.NCId,
    NCInfoPageLink: NCInfoPageLink ?? this.NCInfoPageLink,
    thumbnail: thumbnail ?? this.thumbnail,
    title: title ?? this.title,
    scrapperId: scrapperId ?? this.scrapperId,
    scrapperNCType: scrapperNCType ?? this.scrapperNCType,
    newChapList: newChapList ?? this.newChapList,
    createdAt: createdAt ?? this.createdAt,
  );
  UpdateNCTableData copyWithCompanion(UpdateNCTableCompanion data) {
    return UpdateNCTableData(
      position: data.position.present ? data.position.value : this.position,
      NCId: data.NCId.present ? data.NCId.value : this.NCId,
      NCInfoPageLink: data.NCInfoPageLink.present
          ? data.NCInfoPageLink.value
          : this.NCInfoPageLink,
      thumbnail: data.thumbnail.present ? data.thumbnail.value : this.thumbnail,
      title: data.title.present ? data.title.value : this.title,
      scrapperId: data.scrapperId.present
          ? data.scrapperId.value
          : this.scrapperId,
      scrapperNCType: data.scrapperNCType.present
          ? data.scrapperNCType.value
          : this.scrapperNCType,
      newChapList: data.newChapList.present
          ? data.newChapList.value
          : this.newChapList,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UpdateNCTableData(')
          ..write('position: $position, ')
          ..write('NCId: $NCId, ')
          ..write('NCInfoPageLink: $NCInfoPageLink, ')
          ..write('thumbnail: $thumbnail, ')
          ..write('title: $title, ')
          ..write('scrapperId: $scrapperId, ')
          ..write('scrapperNCType: $scrapperNCType, ')
          ..write('newChapList: $newChapList, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    position,
    NCId,
    NCInfoPageLink,
    thumbnail,
    title,
    scrapperId,
    scrapperNCType,
    newChapList,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UpdateNCTableData &&
          other.position == this.position &&
          other.NCId == this.NCId &&
          other.NCInfoPageLink == this.NCInfoPageLink &&
          other.thumbnail == this.thumbnail &&
          other.title == this.title &&
          other.scrapperId == this.scrapperId &&
          other.scrapperNCType == this.scrapperNCType &&
          other.newChapList == this.newChapList &&
          other.createdAt == this.createdAt);
}

class UpdateNCTableCompanion extends UpdateCompanion<UpdateNCTableData> {
  final Value<int> position;
  final Value<String> NCId;
  final Value<String> NCInfoPageLink;
  final Value<String> thumbnail;
  final Value<String> title;
  final Value<String> scrapperId;
  final Value<MainNCTypes> scrapperNCType;
  final Value<List<UpdateChapObj>> newChapList;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const UpdateNCTableCompanion({
    this.position = const Value.absent(),
    this.NCId = const Value.absent(),
    this.NCInfoPageLink = const Value.absent(),
    this.thumbnail = const Value.absent(),
    this.title = const Value.absent(),
    this.scrapperId = const Value.absent(),
    this.scrapperNCType = const Value.absent(),
    this.newChapList = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UpdateNCTableCompanion.insert({
    required int position,
    required String NCId,
    required String NCInfoPageLink,
    required String thumbnail,
    required String title,
    required String scrapperId,
    required MainNCTypes scrapperNCType,
    required List<UpdateChapObj> newChapList,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : position = Value(position),
       NCId = Value(NCId),
       NCInfoPageLink = Value(NCInfoPageLink),
       thumbnail = Value(thumbnail),
       title = Value(title),
       scrapperId = Value(scrapperId),
       scrapperNCType = Value(scrapperNCType),
       newChapList = Value(newChapList),
       createdAt = Value(createdAt);
  static Insertable<UpdateNCTableData> custom({
    Expression<int>? position,
    Expression<String>? NCId,
    Expression<String>? NCInfoPageLink,
    Expression<String>? thumbnail,
    Expression<String>? title,
    Expression<String>? scrapperId,
    Expression<String>? scrapperNCType,
    Expression<String>? newChapList,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (position != null) 'position': position,
      if (NCId != null) 'n_c_id': NCId,
      if (NCInfoPageLink != null) 'n_c_info_page_link': NCInfoPageLink,
      if (thumbnail != null) 'thumbnail': thumbnail,
      if (title != null) 'title': title,
      if (scrapperId != null) 'scrapper_id': scrapperId,
      if (scrapperNCType != null) 'scrapper_n_c_type': scrapperNCType,
      if (newChapList != null) 'new_chap_list': newChapList,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UpdateNCTableCompanion copyWith({
    Value<int>? position,
    Value<String>? NCId,
    Value<String>? NCInfoPageLink,
    Value<String>? thumbnail,
    Value<String>? title,
    Value<String>? scrapperId,
    Value<MainNCTypes>? scrapperNCType,
    Value<List<UpdateChapObj>>? newChapList,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return UpdateNCTableCompanion(
      position: position ?? this.position,
      NCId: NCId ?? this.NCId,
      NCInfoPageLink: NCInfoPageLink ?? this.NCInfoPageLink,
      thumbnail: thumbnail ?? this.thumbnail,
      title: title ?? this.title,
      scrapperId: scrapperId ?? this.scrapperId,
      scrapperNCType: scrapperNCType ?? this.scrapperNCType,
      newChapList: newChapList ?? this.newChapList,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (NCId.present) {
      map['n_c_id'] = Variable<String>(NCId.value);
    }
    if (NCInfoPageLink.present) {
      map['n_c_info_page_link'] = Variable<String>(NCInfoPageLink.value);
    }
    if (thumbnail.present) {
      map['thumbnail'] = Variable<String>(thumbnail.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (scrapperId.present) {
      map['scrapper_id'] = Variable<String>(scrapperId.value);
    }
    if (scrapperNCType.present) {
      map['scrapper_n_c_type'] = Variable<String>(
        $UpdateNCTableTable.$converterscrapperNCType.toSql(
          scrapperNCType.value,
        ),
      );
    }
    if (newChapList.present) {
      map['new_chap_list'] = Variable<String>(
        $UpdateNCTableTable.$converternewChapList.toSql(newChapList.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UpdateNCTableCompanion(')
          ..write('position: $position, ')
          ..write('NCId: $NCId, ')
          ..write('NCInfoPageLink: $NCInfoPageLink, ')
          ..write('thumbnail: $thumbnail, ')
          ..write('title: $title, ')
          ..write('scrapperId: $scrapperId, ')
          ..write('scrapperNCType: $scrapperNCType, ')
          ..write('newChapList: $newChapList, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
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

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $TodoItemsTable todoItems = $TodoItemsTable(this);
  late final $NCTableTable nCTable = $NCTableTable(this);
  late final $ChapTableTable chapTable = $ChapTableTable(this);
  late final $UpdateNCTableTable updateNCTable = $UpdateNCTableTable(this);
  late final $ImgListTable imgList = $ImgListTable(this);
  late final $NovelParaListTable novelParaList = $NovelParaListTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    todoItems,
    nCTable,
    chapTable,
    updateNCTable,
    imgList,
    novelParaList,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'n_c_table',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('chap_table', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'n_c_table',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [TableUpdate('chap_table', kind: UpdateKind.update)],
    ),
  ]);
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
    extends Composer<_$AppDatabase, $TodoItemsTable> {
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
    extends Composer<_$AppDatabase, $TodoItemsTable> {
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
    extends Composer<_$AppDatabase, $TodoItemsTable> {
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
          _$AppDatabase,
          $TodoItemsTable,
          TodoItem,
          $$TodoItemsTableFilterComposer,
          $$TodoItemsTableOrderingComposer,
          $$TodoItemsTableAnnotationComposer,
          $$TodoItemsTableCreateCompanionBuilder,
          $$TodoItemsTableUpdateCompanionBuilder,
          (TodoItem, BaseReferences<_$AppDatabase, $TodoItemsTable, TodoItem>),
          TodoItem,
          PrefetchHooks Function()
        > {
  $$TodoItemsTableTableManager(_$AppDatabase db, $TodoItemsTable table)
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
      _$AppDatabase,
      $TodoItemsTable,
      TodoItem,
      $$TodoItemsTableFilterComposer,
      $$TodoItemsTableOrderingComposer,
      $$TodoItemsTableAnnotationComposer,
      $$TodoItemsTableCreateCompanionBuilder,
      $$TodoItemsTableUpdateCompanionBuilder,
      (TodoItem, BaseReferences<_$AppDatabase, $TodoItemsTable, TodoItem>),
      TodoItem,
      PrefetchHooks Function()
    >;
typedef $$NCTableTableCreateCompanionBuilder =
    NCTableCompanion Function({
      required String NCId,
      required String NCInfoPageLink,
      required String thumbnail,
      required String title,
      required String description,
      required String scrapperId,
      Value<String?> author,
      Value<String?> tags,
      Value<String?> lastReadChapId,
      required MainNCTypes scrapperNCType,
      Value<NCStatus?> status,
      Value<bool> isFav,
      required DateTime createdAt,
      required DateTime updatedAt,
      required DateTime lastReadAt,
      Value<int> rowid,
    });
typedef $$NCTableTableUpdateCompanionBuilder =
    NCTableCompanion Function({
      Value<String> NCId,
      Value<String> NCInfoPageLink,
      Value<String> thumbnail,
      Value<String> title,
      Value<String> description,
      Value<String> scrapperId,
      Value<String?> author,
      Value<String?> tags,
      Value<String?> lastReadChapId,
      Value<MainNCTypes> scrapperNCType,
      Value<NCStatus?> status,
      Value<bool> isFav,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime> lastReadAt,
      Value<int> rowid,
    });

final class $$NCTableTableReferences
    extends BaseReferences<_$AppDatabase, $NCTableTable, NCTableData> {
  $$NCTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ChapTableTable, List<ChapTableData>>
  _chapTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.chapTable,
    aliasName: $_aliasNameGenerator(db.nCTable.NCId, db.chapTable.NCId),
  );

  $$ChapTableTableProcessedTableManager get chapTableRefs {
    final manager = $$ChapTableTableTableManager(
      $_db,
      $_db.chapTable,
    ).filter((f) => f.NCId.NCId.sqlEquals($_itemColumn<String>('n_c_id')!));

    final cache = $_typedResult.readTableOrNull(_chapTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$NCTableTableFilterComposer
    extends Composer<_$AppDatabase, $NCTableTable> {
  $$NCTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get NCId => $composableBuilder(
    column: $table.NCId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get NCInfoPageLink => $composableBuilder(
    column: $table.NCInfoPageLink,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnail => $composableBuilder(
    column: $table.thumbnail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scrapperId => $composableBuilder(
    column: $table.scrapperId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastReadChapId => $composableBuilder(
    column: $table.lastReadChapId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MainNCTypes, MainNCTypes, String>
  get scrapperNCType => $composableBuilder(
    column: $table.scrapperNCType,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<NCStatus?, NCStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get isFav => $composableBuilder(
    column: $table.isFav,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReadAt => $composableBuilder(
    column: $table.lastReadAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> chapTableRefs(
    Expression<bool> Function($$ChapTableTableFilterComposer f) f,
  ) {
    final $$ChapTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.NCId,
      referencedTable: $db.chapTable,
      getReferencedColumn: (t) => t.NCId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChapTableTableFilterComposer(
            $db: $db,
            $table: $db.chapTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$NCTableTableOrderingComposer
    extends Composer<_$AppDatabase, $NCTableTable> {
  $$NCTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get NCId => $composableBuilder(
    column: $table.NCId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get NCInfoPageLink => $composableBuilder(
    column: $table.NCInfoPageLink,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnail => $composableBuilder(
    column: $table.thumbnail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scrapperId => $composableBuilder(
    column: $table.scrapperId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastReadChapId => $composableBuilder(
    column: $table.lastReadChapId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scrapperNCType => $composableBuilder(
    column: $table.scrapperNCType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFav => $composableBuilder(
    column: $table.isFav,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReadAt => $composableBuilder(
    column: $table.lastReadAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NCTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $NCTableTable> {
  $$NCTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get NCId =>
      $composableBuilder(column: $table.NCId, builder: (column) => column);

  GeneratedColumn<String> get NCInfoPageLink => $composableBuilder(
    column: $table.NCInfoPageLink,
    builder: (column) => column,
  );

  GeneratedColumn<String> get thumbnail =>
      $composableBuilder(column: $table.thumbnail, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get scrapperId => $composableBuilder(
    column: $table.scrapperId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<String> get lastReadChapId => $composableBuilder(
    column: $table.lastReadChapId,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<MainNCTypes, String> get scrapperNCType =>
      $composableBuilder(
        column: $table.scrapperNCType,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<NCStatus?, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<bool> get isFav =>
      $composableBuilder(column: $table.isFav, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReadAt => $composableBuilder(
    column: $table.lastReadAt,
    builder: (column) => column,
  );

  Expression<T> chapTableRefs<T extends Object>(
    Expression<T> Function($$ChapTableTableAnnotationComposer a) f,
  ) {
    final $$ChapTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.NCId,
      referencedTable: $db.chapTable,
      getReferencedColumn: (t) => t.NCId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChapTableTableAnnotationComposer(
            $db: $db,
            $table: $db.chapTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$NCTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NCTableTable,
          NCTableData,
          $$NCTableTableFilterComposer,
          $$NCTableTableOrderingComposer,
          $$NCTableTableAnnotationComposer,
          $$NCTableTableCreateCompanionBuilder,
          $$NCTableTableUpdateCompanionBuilder,
          (NCTableData, $$NCTableTableReferences),
          NCTableData,
          PrefetchHooks Function({bool chapTableRefs})
        > {
  $$NCTableTableTableManager(_$AppDatabase db, $NCTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NCTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NCTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NCTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> NCId = const Value.absent(),
                Value<String> NCInfoPageLink = const Value.absent(),
                Value<String> thumbnail = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> scrapperId = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<String?> tags = const Value.absent(),
                Value<String?> lastReadChapId = const Value.absent(),
                Value<MainNCTypes> scrapperNCType = const Value.absent(),
                Value<NCStatus?> status = const Value.absent(),
                Value<bool> isFav = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime> lastReadAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NCTableCompanion(
                NCId: NCId,
                NCInfoPageLink: NCInfoPageLink,
                thumbnail: thumbnail,
                title: title,
                description: description,
                scrapperId: scrapperId,
                author: author,
                tags: tags,
                lastReadChapId: lastReadChapId,
                scrapperNCType: scrapperNCType,
                status: status,
                isFav: isFav,
                createdAt: createdAt,
                updatedAt: updatedAt,
                lastReadAt: lastReadAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String NCId,
                required String NCInfoPageLink,
                required String thumbnail,
                required String title,
                required String description,
                required String scrapperId,
                Value<String?> author = const Value.absent(),
                Value<String?> tags = const Value.absent(),
                Value<String?> lastReadChapId = const Value.absent(),
                required MainNCTypes scrapperNCType,
                Value<NCStatus?> status = const Value.absent(),
                Value<bool> isFav = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                required DateTime lastReadAt,
                Value<int> rowid = const Value.absent(),
              }) => NCTableCompanion.insert(
                NCId: NCId,
                NCInfoPageLink: NCInfoPageLink,
                thumbnail: thumbnail,
                title: title,
                description: description,
                scrapperId: scrapperId,
                author: author,
                tags: tags,
                lastReadChapId: lastReadChapId,
                scrapperNCType: scrapperNCType,
                status: status,
                isFav: isFav,
                createdAt: createdAt,
                updatedAt: updatedAt,
                lastReadAt: lastReadAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$NCTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({chapTableRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (chapTableRefs) db.chapTable],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (chapTableRefs)
                    await $_getPrefetchedData<
                      NCTableData,
                      $NCTableTable,
                      ChapTableData
                    >(
                      currentTable: table,
                      referencedTable: $$NCTableTableReferences
                          ._chapTableRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$NCTableTableReferences(db, table, p0).chapTableRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.NCId == item.NCId),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$NCTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NCTableTable,
      NCTableData,
      $$NCTableTableFilterComposer,
      $$NCTableTableOrderingComposer,
      $$NCTableTableAnnotationComposer,
      $$NCTableTableCreateCompanionBuilder,
      $$NCTableTableUpdateCompanionBuilder,
      (NCTableData, $$NCTableTableReferences),
      NCTableData,
      PrefetchHooks Function({bool chapTableRefs})
    >;
typedef $$ChapTableTableCreateCompanionBuilder =
    ChapTableCompanion Function({
      required String NCId,
      required String chapUrl,
      required String chapName,
      required String chapId,
      required String scrapperId,
      Value<String?> providerName,
      required MainNCTypes scrapperNCType,
      required int chapSortNum,
      required int progress,
      Value<bool> isDownloaded,
      Value<DateTime?> releaseDate,
      Value<int> rowid,
    });
typedef $$ChapTableTableUpdateCompanionBuilder =
    ChapTableCompanion Function({
      Value<String> NCId,
      Value<String> chapUrl,
      Value<String> chapName,
      Value<String> chapId,
      Value<String> scrapperId,
      Value<String?> providerName,
      Value<MainNCTypes> scrapperNCType,
      Value<int> chapSortNum,
      Value<int> progress,
      Value<bool> isDownloaded,
      Value<DateTime?> releaseDate,
      Value<int> rowid,
    });

final class $$ChapTableTableReferences
    extends BaseReferences<_$AppDatabase, $ChapTableTable, ChapTableData> {
  $$ChapTableTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $NCTableTable _NCIdTable(_$AppDatabase db) => db.nCTable.createAlias(
    $_aliasNameGenerator(db.chapTable.NCId, db.nCTable.NCId),
  );

  $$NCTableTableProcessedTableManager get NCId {
    final $_column = $_itemColumn<String>('n_c_id')!;

    final manager = $$NCTableTableTableManager(
      $_db,
      $_db.nCTable,
    ).filter((f) => f.NCId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_NCIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ChapTableTableFilterComposer
    extends Composer<_$AppDatabase, $ChapTableTable> {
  $$ChapTableTableFilterComposer({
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

  ColumnFilters<String> get chapName => $composableBuilder(
    column: $table.chapName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chapId => $composableBuilder(
    column: $table.chapId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scrapperId => $composableBuilder(
    column: $table.scrapperId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get providerName => $composableBuilder(
    column: $table.providerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MainNCTypes, MainNCTypes, String>
  get scrapperNCType => $composableBuilder(
    column: $table.scrapperNCType,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get chapSortNum => $composableBuilder(
    column: $table.chapSortNum,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDownloaded => $composableBuilder(
    column: $table.isDownloaded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get releaseDate => $composableBuilder(
    column: $table.releaseDate,
    builder: (column) => ColumnFilters(column),
  );

  $$NCTableTableFilterComposer get NCId {
    final $$NCTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.NCId,
      referencedTable: $db.nCTable,
      getReferencedColumn: (t) => t.NCId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NCTableTableFilterComposer(
            $db: $db,
            $table: $db.nCTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChapTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ChapTableTable> {
  $$ChapTableTableOrderingComposer({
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

  ColumnOrderings<String> get chapName => $composableBuilder(
    column: $table.chapName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chapId => $composableBuilder(
    column: $table.chapId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scrapperId => $composableBuilder(
    column: $table.scrapperId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get providerName => $composableBuilder(
    column: $table.providerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scrapperNCType => $composableBuilder(
    column: $table.scrapperNCType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapSortNum => $composableBuilder(
    column: $table.chapSortNum,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDownloaded => $composableBuilder(
    column: $table.isDownloaded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get releaseDate => $composableBuilder(
    column: $table.releaseDate,
    builder: (column) => ColumnOrderings(column),
  );

  $$NCTableTableOrderingComposer get NCId {
    final $$NCTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.NCId,
      referencedTable: $db.nCTable,
      getReferencedColumn: (t) => t.NCId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NCTableTableOrderingComposer(
            $db: $db,
            $table: $db.nCTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChapTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChapTableTable> {
  $$ChapTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get chapUrl =>
      $composableBuilder(column: $table.chapUrl, builder: (column) => column);

  GeneratedColumn<String> get chapName =>
      $composableBuilder(column: $table.chapName, builder: (column) => column);

  GeneratedColumn<String> get chapId =>
      $composableBuilder(column: $table.chapId, builder: (column) => column);

  GeneratedColumn<String> get scrapperId => $composableBuilder(
    column: $table.scrapperId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get providerName => $composableBuilder(
    column: $table.providerName,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<MainNCTypes, String> get scrapperNCType =>
      $composableBuilder(
        column: $table.scrapperNCType,
        builder: (column) => column,
      );

  GeneratedColumn<int> get chapSortNum => $composableBuilder(
    column: $table.chapSortNum,
    builder: (column) => column,
  );

  GeneratedColumn<int> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<bool> get isDownloaded => $composableBuilder(
    column: $table.isDownloaded,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get releaseDate => $composableBuilder(
    column: $table.releaseDate,
    builder: (column) => column,
  );

  $$NCTableTableAnnotationComposer get NCId {
    final $$NCTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.NCId,
      referencedTable: $db.nCTable,
      getReferencedColumn: (t) => t.NCId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NCTableTableAnnotationComposer(
            $db: $db,
            $table: $db.nCTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChapTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChapTableTable,
          ChapTableData,
          $$ChapTableTableFilterComposer,
          $$ChapTableTableOrderingComposer,
          $$ChapTableTableAnnotationComposer,
          $$ChapTableTableCreateCompanionBuilder,
          $$ChapTableTableUpdateCompanionBuilder,
          (ChapTableData, $$ChapTableTableReferences),
          ChapTableData,
          PrefetchHooks Function({bool NCId})
        > {
  $$ChapTableTableTableManager(_$AppDatabase db, $ChapTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChapTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChapTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChapTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> NCId = const Value.absent(),
                Value<String> chapUrl = const Value.absent(),
                Value<String> chapName = const Value.absent(),
                Value<String> chapId = const Value.absent(),
                Value<String> scrapperId = const Value.absent(),
                Value<String?> providerName = const Value.absent(),
                Value<MainNCTypes> scrapperNCType = const Value.absent(),
                Value<int> chapSortNum = const Value.absent(),
                Value<int> progress = const Value.absent(),
                Value<bool> isDownloaded = const Value.absent(),
                Value<DateTime?> releaseDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChapTableCompanion(
                NCId: NCId,
                chapUrl: chapUrl,
                chapName: chapName,
                chapId: chapId,
                scrapperId: scrapperId,
                providerName: providerName,
                scrapperNCType: scrapperNCType,
                chapSortNum: chapSortNum,
                progress: progress,
                isDownloaded: isDownloaded,
                releaseDate: releaseDate,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String NCId,
                required String chapUrl,
                required String chapName,
                required String chapId,
                required String scrapperId,
                Value<String?> providerName = const Value.absent(),
                required MainNCTypes scrapperNCType,
                required int chapSortNum,
                required int progress,
                Value<bool> isDownloaded = const Value.absent(),
                Value<DateTime?> releaseDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChapTableCompanion.insert(
                NCId: NCId,
                chapUrl: chapUrl,
                chapName: chapName,
                chapId: chapId,
                scrapperId: scrapperId,
                providerName: providerName,
                scrapperNCType: scrapperNCType,
                chapSortNum: chapSortNum,
                progress: progress,
                isDownloaded: isDownloaded,
                releaseDate: releaseDate,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ChapTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({NCId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (NCId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.NCId,
                                referencedTable:
                                    $$ChapTableTableReferences._NCIdTable(db),
                                referencedColumn:
                                    $$ChapTableTableReferences._NCIdTable(
                                      db,
                                    ).NCId,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ChapTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChapTableTable,
      ChapTableData,
      $$ChapTableTableFilterComposer,
      $$ChapTableTableOrderingComposer,
      $$ChapTableTableAnnotationComposer,
      $$ChapTableTableCreateCompanionBuilder,
      $$ChapTableTableUpdateCompanionBuilder,
      (ChapTableData, $$ChapTableTableReferences),
      ChapTableData,
      PrefetchHooks Function({bool NCId})
    >;
typedef $$UpdateNCTableTableCreateCompanionBuilder =
    UpdateNCTableCompanion Function({
      required int position,
      required String NCId,
      required String NCInfoPageLink,
      required String thumbnail,
      required String title,
      required String scrapperId,
      required MainNCTypes scrapperNCType,
      required List<UpdateChapObj> newChapList,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$UpdateNCTableTableUpdateCompanionBuilder =
    UpdateNCTableCompanion Function({
      Value<int> position,
      Value<String> NCId,
      Value<String> NCInfoPageLink,
      Value<String> thumbnail,
      Value<String> title,
      Value<String> scrapperId,
      Value<MainNCTypes> scrapperNCType,
      Value<List<UpdateChapObj>> newChapList,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$UpdateNCTableTableFilterComposer
    extends Composer<_$AppDatabase, $UpdateNCTableTable> {
  $$UpdateNCTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get NCId => $composableBuilder(
    column: $table.NCId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get NCInfoPageLink => $composableBuilder(
    column: $table.NCInfoPageLink,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnail => $composableBuilder(
    column: $table.thumbnail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scrapperId => $composableBuilder(
    column: $table.scrapperId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MainNCTypes, MainNCTypes, String>
  get scrapperNCType => $composableBuilder(
    column: $table.scrapperNCType,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<
    List<UpdateChapObj>,
    List<UpdateChapObj>,
    String
  >
  get newChapList => $composableBuilder(
    column: $table.newChapList,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UpdateNCTableTableOrderingComposer
    extends Composer<_$AppDatabase, $UpdateNCTableTable> {
  $$UpdateNCTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get NCId => $composableBuilder(
    column: $table.NCId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get NCInfoPageLink => $composableBuilder(
    column: $table.NCInfoPageLink,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnail => $composableBuilder(
    column: $table.thumbnail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scrapperId => $composableBuilder(
    column: $table.scrapperId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scrapperNCType => $composableBuilder(
    column: $table.scrapperNCType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get newChapList => $composableBuilder(
    column: $table.newChapList,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UpdateNCTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $UpdateNCTableTable> {
  $$UpdateNCTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get NCId =>
      $composableBuilder(column: $table.NCId, builder: (column) => column);

  GeneratedColumn<String> get NCInfoPageLink => $composableBuilder(
    column: $table.NCInfoPageLink,
    builder: (column) => column,
  );

  GeneratedColumn<String> get thumbnail =>
      $composableBuilder(column: $table.thumbnail, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get scrapperId => $composableBuilder(
    column: $table.scrapperId,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<MainNCTypes, String> get scrapperNCType =>
      $composableBuilder(
        column: $table.scrapperNCType,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<List<UpdateChapObj>, String>
  get newChapList => $composableBuilder(
    column: $table.newChapList,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$UpdateNCTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UpdateNCTableTable,
          UpdateNCTableData,
          $$UpdateNCTableTableFilterComposer,
          $$UpdateNCTableTableOrderingComposer,
          $$UpdateNCTableTableAnnotationComposer,
          $$UpdateNCTableTableCreateCompanionBuilder,
          $$UpdateNCTableTableUpdateCompanionBuilder,
          (
            UpdateNCTableData,
            BaseReferences<
              _$AppDatabase,
              $UpdateNCTableTable,
              UpdateNCTableData
            >,
          ),
          UpdateNCTableData,
          PrefetchHooks Function()
        > {
  $$UpdateNCTableTableTableManager(_$AppDatabase db, $UpdateNCTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UpdateNCTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UpdateNCTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UpdateNCTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> position = const Value.absent(),
                Value<String> NCId = const Value.absent(),
                Value<String> NCInfoPageLink = const Value.absent(),
                Value<String> thumbnail = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> scrapperId = const Value.absent(),
                Value<MainNCTypes> scrapperNCType = const Value.absent(),
                Value<List<UpdateChapObj>> newChapList = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UpdateNCTableCompanion(
                position: position,
                NCId: NCId,
                NCInfoPageLink: NCInfoPageLink,
                thumbnail: thumbnail,
                title: title,
                scrapperId: scrapperId,
                scrapperNCType: scrapperNCType,
                newChapList: newChapList,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int position,
                required String NCId,
                required String NCInfoPageLink,
                required String thumbnail,
                required String title,
                required String scrapperId,
                required MainNCTypes scrapperNCType,
                required List<UpdateChapObj> newChapList,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => UpdateNCTableCompanion.insert(
                position: position,
                NCId: NCId,
                NCInfoPageLink: NCInfoPageLink,
                thumbnail: thumbnail,
                title: title,
                scrapperId: scrapperId,
                scrapperNCType: scrapperNCType,
                newChapList: newChapList,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UpdateNCTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UpdateNCTableTable,
      UpdateNCTableData,
      $$UpdateNCTableTableFilterComposer,
      $$UpdateNCTableTableOrderingComposer,
      $$UpdateNCTableTableAnnotationComposer,
      $$UpdateNCTableTableCreateCompanionBuilder,
      $$UpdateNCTableTableUpdateCompanionBuilder,
      (
        UpdateNCTableData,
        BaseReferences<_$AppDatabase, $UpdateNCTableTable, UpdateNCTableData>,
      ),
      UpdateNCTableData,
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
    extends Composer<_$AppDatabase, $ImgListTable> {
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
    extends Composer<_$AppDatabase, $ImgListTable> {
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
    extends Composer<_$AppDatabase, $ImgListTable> {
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
          _$AppDatabase,
          $ImgListTable,
          ImgListData,
          $$ImgListTableFilterComposer,
          $$ImgListTableOrderingComposer,
          $$ImgListTableAnnotationComposer,
          $$ImgListTableCreateCompanionBuilder,
          $$ImgListTableUpdateCompanionBuilder,
          (
            ImgListData,
            BaseReferences<_$AppDatabase, $ImgListTable, ImgListData>,
          ),
          ImgListData,
          PrefetchHooks Function()
        > {
  $$ImgListTableTableManager(_$AppDatabase db, $ImgListTable table)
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
      _$AppDatabase,
      $ImgListTable,
      ImgListData,
      $$ImgListTableFilterComposer,
      $$ImgListTableOrderingComposer,
      $$ImgListTableAnnotationComposer,
      $$ImgListTableCreateCompanionBuilder,
      $$ImgListTableUpdateCompanionBuilder,
      (ImgListData, BaseReferences<_$AppDatabase, $ImgListTable, ImgListData>),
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
    extends Composer<_$AppDatabase, $NovelParaListTable> {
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
    extends Composer<_$AppDatabase, $NovelParaListTable> {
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
    extends Composer<_$AppDatabase, $NovelParaListTable> {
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
          _$AppDatabase,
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
              _$AppDatabase,
              $NovelParaListTable,
              NovelParaListData
            >,
          ),
          NovelParaListData,
          PrefetchHooks Function()
        > {
  $$NovelParaListTableTableManager(_$AppDatabase db, $NovelParaListTable table)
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
      _$AppDatabase,
      $NovelParaListTable,
      NovelParaListData,
      $$NovelParaListTableFilterComposer,
      $$NovelParaListTableOrderingComposer,
      $$NovelParaListTableAnnotationComposer,
      $$NovelParaListTableCreateCompanionBuilder,
      $$NovelParaListTableUpdateCompanionBuilder,
      (
        NovelParaListData,
        BaseReferences<_$AppDatabase, $NovelParaListTable, NovelParaListData>,
      ),
      NovelParaListData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TodoItemsTableTableManager get todoItems =>
      $$TodoItemsTableTableManager(_db, _db.todoItems);
  $$NCTableTableTableManager get nCTable =>
      $$NCTableTableTableManager(_db, _db.nCTable);
  $$ChapTableTableTableManager get chapTable =>
      $$ChapTableTableTableManager(_db, _db.chapTable);
  $$UpdateNCTableTableTableManager get updateNCTable =>
      $$UpdateNCTableTableTableManager(_db, _db.updateNCTable);
  $$ImgListTableTableManager get imgList =>
      $$ImgListTableTableManager(_db, _db.imgList);
  $$NovelParaListTableTableManager get novelParaList =>
      $$NovelParaListTableTableManager(_db, _db.novelParaList);
}
