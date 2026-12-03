// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ConversationsTable extends Conversations
    with TableInfo<$ConversationsTable, Conversation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConversationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
    requiredDuringInsert: false,
    defaultValue: const Constant('New chat'),
  );
  static const VerificationMeta _personaIdMeta = const VerificationMeta(
    'personaId',
  );
  @override
  late final GeneratedColumn<String> personaId = GeneratedColumn<String>(
    'persona_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _providerIdMeta = const VerificationMeta(
    'providerId',
  );
  @override
  late final GeneratedColumn<String> providerId = GeneratedColumn<String>(
    'provider_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pinnedMeta = const VerificationMeta('pinned');
  @override
  late final GeneratedColumn<bool> pinned = GeneratedColumn<bool>(
    'pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _branchedFromIdMeta = const VerificationMeta(
    'branchedFromId',
  );
  @override
  late final GeneratedColumn<String> branchedFromId = GeneratedColumn<String>(
    'branched_from_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('app'),
  );
  static const VerificationMeta _mcpServerIdsMeta = const VerificationMeta(
    'mcpServerIds',
  );
  @override
  late final GeneratedColumn<String> mcpServerIds = GeneratedColumn<String>(
    'mcp_server_ids',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    personaId,
    providerId,
    model,
    pinned,
    branchedFromId,
    source,
    mcpServerIds,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'conversations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Conversation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('persona_id')) {
      context.handle(
        _personaIdMeta,
        personaId.isAcceptableOrUnknown(data['persona_id']!, _personaIdMeta),
      );
    }
    if (data.containsKey('provider_id')) {
      context.handle(
        _providerIdMeta,
        providerId.isAcceptableOrUnknown(data['provider_id']!, _providerIdMeta),
      );
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    }
    if (data.containsKey('pinned')) {
      context.handle(
        _pinnedMeta,
        pinned.isAcceptableOrUnknown(data['pinned']!, _pinnedMeta),
      );
    }
    if (data.containsKey('branched_from_id')) {
      context.handle(
        _branchedFromIdMeta,
        branchedFromId.isAcceptableOrUnknown(
          data['branched_from_id']!,
          _branchedFromIdMeta,
        ),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('mcp_server_ids')) {
      context.handle(
        _mcpServerIdsMeta,
        mcpServerIds.isAcceptableOrUnknown(
          data['mcp_server_ids']!,
          _mcpServerIdsMeta,
        ),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Conversation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Conversation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      personaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}persona_id'],
      ),
      providerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_id'],
      ),
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      ),
      pinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pinned'],
      )!,
      branchedFromId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}branched_from_id'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      mcpServerIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mcp_server_ids'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ConversationsTable createAlias(String alias) {
    return $ConversationsTable(attachedDatabase, alias);
  }
}

class Conversation extends DataClass implements Insertable<Conversation> {
  final String id;
  final String title;
  final String? personaId;
  final String? providerId;
  final String? model;
  final bool pinned;

  /// Set when this conversation branched from another one.
  final String? branchedFromId;

  /// `app` or `telegram` — used for the sidebar tag icon.
  final String source;

  /// JSON array of MCP server ids enabled for this conversation.
  final String mcpServerIds;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Conversation({
    required this.id,
    required this.title,
    this.personaId,
    this.providerId,
    this.model,
    required this.pinned,
    this.branchedFromId,
    required this.source,
    required this.mcpServerIds,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || personaId != null) {
      map['persona_id'] = Variable<String>(personaId);
    }
    if (!nullToAbsent || providerId != null) {
      map['provider_id'] = Variable<String>(providerId);
    }
    if (!nullToAbsent || model != null) {
      map['model'] = Variable<String>(model);
    }
    map['pinned'] = Variable<bool>(pinned);
    if (!nullToAbsent || branchedFromId != null) {
      map['branched_from_id'] = Variable<String>(branchedFromId);
    }
    map['source'] = Variable<String>(source);
    map['mcp_server_ids'] = Variable<String>(mcpServerIds);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ConversationsCompanion toCompanion(bool nullToAbsent) {
    return ConversationsCompanion(
      id: Value(id),
      title: Value(title),
      personaId: personaId == null && nullToAbsent
          ? const Value.absent()
          : Value(personaId),
      providerId: providerId == null && nullToAbsent
          ? const Value.absent()
          : Value(providerId),
      model: model == null && nullToAbsent
          ? const Value.absent()
          : Value(model),
      pinned: Value(pinned),
      branchedFromId: branchedFromId == null && nullToAbsent
          ? const Value.absent()
          : Value(branchedFromId),
      source: Value(source),
      mcpServerIds: Value(mcpServerIds),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Conversation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Conversation(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      personaId: serializer.fromJson<String?>(json['personaId']),
      providerId: serializer.fromJson<String?>(json['providerId']),
      model: serializer.fromJson<String?>(json['model']),
      pinned: serializer.fromJson<bool>(json['pinned']),
      branchedFromId: serializer.fromJson<String?>(json['branchedFromId']),
      source: serializer.fromJson<String>(json['source']),
      mcpServerIds: serializer.fromJson<String>(json['mcpServerIds']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'personaId': serializer.toJson<String?>(personaId),
      'providerId': serializer.toJson<String?>(providerId),
      'model': serializer.toJson<String?>(model),
      'pinned': serializer.toJson<bool>(pinned),
      'branchedFromId': serializer.toJson<String?>(branchedFromId),
      'source': serializer.toJson<String>(source),
      'mcpServerIds': serializer.toJson<String>(mcpServerIds),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Conversation copyWith({
    String? id,
    String? title,
    Value<String?> personaId = const Value.absent(),
    Value<String?> providerId = const Value.absent(),
    Value<String?> model = const Value.absent(),
    bool? pinned,
    Value<String?> branchedFromId = const Value.absent(),
    String? source,
    String? mcpServerIds,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Conversation(
    id: id ?? this.id,
    title: title ?? this.title,
    personaId: personaId.present ? personaId.value : this.personaId,
    providerId: providerId.present ? providerId.value : this.providerId,
    model: model.present ? model.value : this.model,
    pinned: pinned ?? this.pinned,
    branchedFromId: branchedFromId.present
        ? branchedFromId.value
        : this.branchedFromId,
    source: source ?? this.source,
    mcpServerIds: mcpServerIds ?? this.mcpServerIds,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Conversation copyWithCompanion(ConversationsCompanion data) {
    return Conversation(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      personaId: data.personaId.present ? data.personaId.value : this.personaId,
      providerId: data.providerId.present
          ? data.providerId.value
          : this.providerId,
      model: data.model.present ? data.model.value : this.model,
      pinned: data.pinned.present ? data.pinned.value : this.pinned,
      branchedFromId: data.branchedFromId.present
          ? data.branchedFromId.value
          : this.branchedFromId,
      source: data.source.present ? data.source.value : this.source,
      mcpServerIds: data.mcpServerIds.present
          ? data.mcpServerIds.value
          : this.mcpServerIds,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Conversation(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('personaId: $personaId, ')
          ..write('providerId: $providerId, ')
          ..write('model: $model, ')
          ..write('pinned: $pinned, ')
          ..write('branchedFromId: $branchedFromId, ')
          ..write('source: $source, ')
          ..write('mcpServerIds: $mcpServerIds, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    personaId,
    providerId,
    model,
    pinned,
    branchedFromId,
    source,
    mcpServerIds,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Conversation &&
          other.id == this.id &&
          other.title == this.title &&
          other.personaId == this.personaId &&
          other.providerId == this.providerId &&
          other.model == this.model &&
          other.pinned == this.pinned &&
          other.branchedFromId == this.branchedFromId &&
          other.source == this.source &&
          other.mcpServerIds == this.mcpServerIds &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ConversationsCompanion extends UpdateCompanion<Conversation> {
  final Value<String> id;
  final Value<String> title;
  final Value<String?> personaId;
  final Value<String?> providerId;
  final Value<String?> model;
  final Value<bool> pinned;
  final Value<String?> branchedFromId;
  final Value<String> source;
  final Value<String> mcpServerIds;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ConversationsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.personaId = const Value.absent(),
    this.providerId = const Value.absent(),
    this.model = const Value.absent(),
    this.pinned = const Value.absent(),
    this.branchedFromId = const Value.absent(),
    this.source = const Value.absent(),
    this.mcpServerIds = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConversationsCompanion.insert({
    required String id,
    this.title = const Value.absent(),
    this.personaId = const Value.absent(),
    this.providerId = const Value.absent(),
    this.model = const Value.absent(),
    this.pinned = const Value.absent(),
    this.branchedFromId = const Value.absent(),
    this.source = const Value.absent(),
    this.mcpServerIds = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Conversation> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? personaId,
    Expression<String>? providerId,
    Expression<String>? model,
    Expression<bool>? pinned,
    Expression<String>? branchedFromId,
    Expression<String>? source,
    Expression<String>? mcpServerIds,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (personaId != null) 'persona_id': personaId,
      if (providerId != null) 'provider_id': providerId,
      if (model != null) 'model': model,
      if (pinned != null) 'pinned': pinned,
      if (branchedFromId != null) 'branched_from_id': branchedFromId,
      if (source != null) 'source': source,
      if (mcpServerIds != null) 'mcp_server_ids': mcpServerIds,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConversationsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String?>? personaId,
    Value<String?>? providerId,
    Value<String?>? model,
    Value<bool>? pinned,
    Value<String?>? branchedFromId,
    Value<String>? source,
    Value<String>? mcpServerIds,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ConversationsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      personaId: personaId ?? this.personaId,
      providerId: providerId ?? this.providerId,
      model: model ?? this.model,
      pinned: pinned ?? this.pinned,
      branchedFromId: branchedFromId ?? this.branchedFromId,
      source: source ?? this.source,
      mcpServerIds: mcpServerIds ?? this.mcpServerIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (personaId.present) {
      map['persona_id'] = Variable<String>(personaId.value);
    }
    if (providerId.present) {
      map['provider_id'] = Variable<String>(providerId.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (pinned.present) {
      map['pinned'] = Variable<bool>(pinned.value);
    }
    if (branchedFromId.present) {
      map['branched_from_id'] = Variable<String>(branchedFromId.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (mcpServerIds.present) {
      map['mcp_server_ids'] = Variable<String>(mcpServerIds.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConversationsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('personaId: $personaId, ')
          ..write('providerId: $providerId, ')
          ..write('model: $model, ')
          ..write('pinned: $pinned, ')
          ..write('branchedFromId: $branchedFromId, ')
          ..write('source: $source, ')
          ..write('mcpServerIds: $mcpServerIds, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MessagesTable extends Messages with TableInfo<$MessagesTable, Message> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _conversationIdMeta = const VerificationMeta(
    'conversationId',
  );
  @override
  late final GeneratedColumn<String> conversationId = GeneratedColumn<String>(
    'conversation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES conversations (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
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
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _toolCallsJsonMeta = const VerificationMeta(
    'toolCallsJson',
  );
  @override
  late final GeneratedColumn<String> toolCallsJson = GeneratedColumn<String>(
    'tool_calls_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _toolCallIdMeta = const VerificationMeta(
    'toolCallId',
  );
  @override
  late final GeneratedColumn<String> toolCallId = GeneratedColumn<String>(
    'tool_call_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _toolNameMeta = const VerificationMeta(
    'toolName',
  );
  @override
  late final GeneratedColumn<String> toolName = GeneratedColumn<String>(
    'tool_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attachmentsJsonMeta = const VerificationMeta(
    'attachmentsJson',
  );
  @override
  late final GeneratedColumn<String> attachmentsJson = GeneratedColumn<String>(
    'attachments_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _promptTokensMeta = const VerificationMeta(
    'promptTokens',
  );
  @override
  late final GeneratedColumn<int> promptTokens = GeneratedColumn<int>(
    'prompt_tokens',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completionTokensMeta = const VerificationMeta(
    'completionTokens',
  );
  @override
  late final GeneratedColumn<int> completionTokens = GeneratedColumn<int>(
    'completion_tokens',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
    id,
    conversationId,
    role,
    content,
    toolCallsJson,
    toolCallId,
    toolName,
    attachmentsJson,
    promptTokens,
    completionTokens,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<Message> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('conversation_id')) {
      context.handle(
        _conversationIdMeta,
        conversationId.isAcceptableOrUnknown(
          data['conversation_id']!,
          _conversationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conversationIdMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    }
    if (data.containsKey('tool_calls_json')) {
      context.handle(
        _toolCallsJsonMeta,
        toolCallsJson.isAcceptableOrUnknown(
          data['tool_calls_json']!,
          _toolCallsJsonMeta,
        ),
      );
    }
    if (data.containsKey('tool_call_id')) {
      context.handle(
        _toolCallIdMeta,
        toolCallId.isAcceptableOrUnknown(
          data['tool_call_id']!,
          _toolCallIdMeta,
        ),
      );
    }
    if (data.containsKey('tool_name')) {
      context.handle(
        _toolNameMeta,
        toolName.isAcceptableOrUnknown(data['tool_name']!, _toolNameMeta),
      );
    }
    if (data.containsKey('attachments_json')) {
      context.handle(
        _attachmentsJsonMeta,
        attachmentsJson.isAcceptableOrUnknown(
          data['attachments_json']!,
          _attachmentsJsonMeta,
        ),
      );
    }
    if (data.containsKey('prompt_tokens')) {
      context.handle(
        _promptTokensMeta,
        promptTokens.isAcceptableOrUnknown(
          data['prompt_tokens']!,
          _promptTokensMeta,
        ),
      );
    }
    if (data.containsKey('completion_tokens')) {
      context.handle(
        _completionTokensMeta,
        completionTokens.isAcceptableOrUnknown(
          data['completion_tokens']!,
          _completionTokensMeta,
        ),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Message map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Message(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      conversationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation_id'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      toolCallsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tool_calls_json'],
      ),
      toolCallId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tool_call_id'],
      ),
      toolName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tool_name'],
      ),
      attachmentsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attachments_json'],
      ),
      promptTokens: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prompt_tokens'],
      ),
      completionTokens: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completion_tokens'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MessagesTable createAlias(String alias) {
    return $MessagesTable(attachedDatabase, alias);
  }
}

class Message extends DataClass implements Insertable<Message> {
  final String id;
  final String conversationId;
  final String role;
  final String content;
  final String? toolCallsJson;
  final String? toolCallId;
  final String? toolName;
  final String? attachmentsJson;
  final int? promptTokens;
  final int? completionTokens;
  final DateTime createdAt;
  const Message({
    required this.id,
    required this.conversationId,
    required this.role,
    required this.content,
    this.toolCallsJson,
    this.toolCallId,
    this.toolName,
    this.attachmentsJson,
    this.promptTokens,
    this.completionTokens,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['conversation_id'] = Variable<String>(conversationId);
    map['role'] = Variable<String>(role);
    map['content'] = Variable<String>(content);
    if (!nullToAbsent || toolCallsJson != null) {
      map['tool_calls_json'] = Variable<String>(toolCallsJson);
    }
    if (!nullToAbsent || toolCallId != null) {
      map['tool_call_id'] = Variable<String>(toolCallId);
    }
    if (!nullToAbsent || toolName != null) {
      map['tool_name'] = Variable<String>(toolName);
    }
    if (!nullToAbsent || attachmentsJson != null) {
      map['attachments_json'] = Variable<String>(attachmentsJson);
    }
    if (!nullToAbsent || promptTokens != null) {
      map['prompt_tokens'] = Variable<int>(promptTokens);
    }
    if (!nullToAbsent || completionTokens != null) {
      map['completion_tokens'] = Variable<int>(completionTokens);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MessagesCompanion toCompanion(bool nullToAbsent) {
    return MessagesCompanion(
      id: Value(id),
      conversationId: Value(conversationId),
      role: Value(role),
      content: Value(content),
      toolCallsJson: toolCallsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(toolCallsJson),
      toolCallId: toolCallId == null && nullToAbsent
          ? const Value.absent()
          : Value(toolCallId),
      toolName: toolName == null && nullToAbsent
          ? const Value.absent()
          : Value(toolName),
      attachmentsJson: attachmentsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(attachmentsJson),
      promptTokens: promptTokens == null && nullToAbsent
          ? const Value.absent()
          : Value(promptTokens),
      completionTokens: completionTokens == null && nullToAbsent
          ? const Value.absent()
          : Value(completionTokens),
      createdAt: Value(createdAt),
    );
  }

  factory Message.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Message(
      id: serializer.fromJson<String>(json['id']),
      conversationId: serializer.fromJson<String>(json['conversationId']),
      role: serializer.fromJson<String>(json['role']),
      content: serializer.fromJson<String>(json['content']),
      toolCallsJson: serializer.fromJson<String?>(json['toolCallsJson']),
      toolCallId: serializer.fromJson<String?>(json['toolCallId']),
      toolName: serializer.fromJson<String?>(json['toolName']),
      attachmentsJson: serializer.fromJson<String?>(json['attachmentsJson']),
      promptTokens: serializer.fromJson<int?>(json['promptTokens']),
      completionTokens: serializer.fromJson<int?>(json['completionTokens']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'conversationId': serializer.toJson<String>(conversationId),
      'role': serializer.toJson<String>(role),
      'content': serializer.toJson<String>(content),
      'toolCallsJson': serializer.toJson<String?>(toolCallsJson),
      'toolCallId': serializer.toJson<String?>(toolCallId),
      'toolName': serializer.toJson<String?>(toolName),
      'attachmentsJson': serializer.toJson<String?>(attachmentsJson),
      'promptTokens': serializer.toJson<int?>(promptTokens),
      'completionTokens': serializer.toJson<int?>(completionTokens),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Message copyWith({
    String? id,
    String? conversationId,
    String? role,
    String? content,
    Value<String?> toolCallsJson = const Value.absent(),
    Value<String?> toolCallId = const Value.absent(),
    Value<String?> toolName = const Value.absent(),
    Value<String?> attachmentsJson = const Value.absent(),
    Value<int?> promptTokens = const Value.absent(),
    Value<int?> completionTokens = const Value.absent(),
    DateTime? createdAt,
  }) => Message(
    id: id ?? this.id,
    conversationId: conversationId ?? this.conversationId,
    role: role ?? this.role,
    content: content ?? this.content,
    toolCallsJson: toolCallsJson.present
        ? toolCallsJson.value
        : this.toolCallsJson,
    toolCallId: toolCallId.present ? toolCallId.value : this.toolCallId,
    toolName: toolName.present ? toolName.value : this.toolName,
    attachmentsJson: attachmentsJson.present
        ? attachmentsJson.value
        : this.attachmentsJson,
    promptTokens: promptTokens.present ? promptTokens.value : this.promptTokens,
    completionTokens: completionTokens.present
        ? completionTokens.value
        : this.completionTokens,
    createdAt: createdAt ?? this.createdAt,
  );
  Message copyWithCompanion(MessagesCompanion data) {
    return Message(
      id: data.id.present ? data.id.value : this.id,
      conversationId: data.conversationId.present
          ? data.conversationId.value
          : this.conversationId,
      role: data.role.present ? data.role.value : this.role,
      content: data.content.present ? data.content.value : this.content,
      toolCallsJson: data.toolCallsJson.present
          ? data.toolCallsJson.value
          : this.toolCallsJson,
      toolCallId: data.toolCallId.present
          ? data.toolCallId.value
          : this.toolCallId,
      toolName: data.toolName.present ? data.toolName.value : this.toolName,
      attachmentsJson: data.attachmentsJson.present
          ? data.attachmentsJson.value
          : this.attachmentsJson,
      promptTokens: data.promptTokens.present
          ? data.promptTokens.value
          : this.promptTokens,
      completionTokens: data.completionTokens.present
          ? data.completionTokens.value
          : this.completionTokens,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Message(')
          ..write('id: $id, ')
          ..write('conversationId: $conversationId, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('toolCallsJson: $toolCallsJson, ')
          ..write('toolCallId: $toolCallId, ')
          ..write('toolName: $toolName, ')
          ..write('attachmentsJson: $attachmentsJson, ')
          ..write('promptTokens: $promptTokens, ')
          ..write('completionTokens: $completionTokens, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    conversationId,
    role,
    content,
    toolCallsJson,
    toolCallId,
    toolName,
    attachmentsJson,
    promptTokens,
    completionTokens,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Message &&
          other.id == this.id &&
          other.conversationId == this.conversationId &&
          other.role == this.role &&
          other.content == this.content &&
          other.toolCallsJson == this.toolCallsJson &&
          other.toolCallId == this.toolCallId &&
          other.toolName == this.toolName &&
          other.attachmentsJson == this.attachmentsJson &&
          other.promptTokens == this.promptTokens &&
          other.completionTokens == this.completionTokens &&
          other.createdAt == this.createdAt);
}

class MessagesCompanion extends UpdateCompanion<Message> {
  final Value<String> id;
  final Value<String> conversationId;
  final Value<String> role;
  final Value<String> content;
  final Value<String?> toolCallsJson;
  final Value<String?> toolCallId;
  final Value<String?> toolName;
  final Value<String?> attachmentsJson;
  final Value<int?> promptTokens;
  final Value<int?> completionTokens;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const MessagesCompanion({
    this.id = const Value.absent(),
    this.conversationId = const Value.absent(),
    this.role = const Value.absent(),
    this.content = const Value.absent(),
    this.toolCallsJson = const Value.absent(),
    this.toolCallId = const Value.absent(),
    this.toolName = const Value.absent(),
    this.attachmentsJson = const Value.absent(),
    this.promptTokens = const Value.absent(),
    this.completionTokens = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MessagesCompanion.insert({
    required String id,
    required String conversationId,
    required String role,
    this.content = const Value.absent(),
    this.toolCallsJson = const Value.absent(),
    this.toolCallId = const Value.absent(),
    this.toolName = const Value.absent(),
    this.attachmentsJson = const Value.absent(),
    this.promptTokens = const Value.absent(),
    this.completionTokens = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       conversationId = Value(conversationId),
       role = Value(role),
       createdAt = Value(createdAt);
  static Insertable<Message> custom({
    Expression<String>? id,
    Expression<String>? conversationId,
    Expression<String>? role,
    Expression<String>? content,
    Expression<String>? toolCallsJson,
    Expression<String>? toolCallId,
    Expression<String>? toolName,
    Expression<String>? attachmentsJson,
    Expression<int>? promptTokens,
    Expression<int>? completionTokens,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (conversationId != null) 'conversation_id': conversationId,
      if (role != null) 'role': role,
      if (content != null) 'content': content,
      if (toolCallsJson != null) 'tool_calls_json': toolCallsJson,
      if (toolCallId != null) 'tool_call_id': toolCallId,
      if (toolName != null) 'tool_name': toolName,
      if (attachmentsJson != null) 'attachments_json': attachmentsJson,
      if (promptTokens != null) 'prompt_tokens': promptTokens,
      if (completionTokens != null) 'completion_tokens': completionTokens,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MessagesCompanion copyWith({
    Value<String>? id,
    Value<String>? conversationId,
    Value<String>? role,
    Value<String>? content,
    Value<String?>? toolCallsJson,
    Value<String?>? toolCallId,
    Value<String?>? toolName,
    Value<String?>? attachmentsJson,
    Value<int?>? promptTokens,
    Value<int?>? completionTokens,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return MessagesCompanion(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      role: role ?? this.role,
      content: content ?? this.content,
      toolCallsJson: toolCallsJson ?? this.toolCallsJson,
      toolCallId: toolCallId ?? this.toolCallId,
      toolName: toolName ?? this.toolName,
      attachmentsJson: attachmentsJson ?? this.attachmentsJson,
      promptTokens: promptTokens ?? this.promptTokens,
      completionTokens: completionTokens ?? this.completionTokens,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (conversationId.present) {
      map['conversation_id'] = Variable<String>(conversationId.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (toolCallsJson.present) {
      map['tool_calls_json'] = Variable<String>(toolCallsJson.value);
    }
    if (toolCallId.present) {
      map['tool_call_id'] = Variable<String>(toolCallId.value);
    }
    if (toolName.present) {
      map['tool_name'] = Variable<String>(toolName.value);
    }
    if (attachmentsJson.present) {
      map['attachments_json'] = Variable<String>(attachmentsJson.value);
    }
    if (promptTokens.present) {
      map['prompt_tokens'] = Variable<int>(promptTokens.value);
    }
    if (completionTokens.present) {
      map['completion_tokens'] = Variable<int>(completionTokens.value);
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
    return (StringBuffer('MessagesCompanion(')
          ..write('id: $id, ')
          ..write('conversationId: $conversationId, ')
          ..write('role: $role, ')
          ..write('content: $content, ')
          ..write('toolCallsJson: $toolCallsJson, ')
          ..write('toolCallId: $toolCallId, ')
          ..write('toolName: $toolName, ')
          ..write('attachmentsJson: $attachmentsJson, ')
          ..write('promptTokens: $promptTokens, ')
          ..write('completionTokens: $completionTokens, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PersonasTable extends Personas with TableInfo<$PersonasTable, Persona> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _systemPromptMeta = const VerificationMeta(
    'systemPrompt',
  );
  @override
  late final GeneratedColumn<String> systemPrompt = GeneratedColumn<String>(
    'system_prompt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('robot'),
  );
  static const VerificationMeta _isBuiltInMeta = const VerificationMeta(
    'isBuiltIn',
  );
  @override
  late final GeneratedColumn<bool> isBuiltIn = GeneratedColumn<bool>(
    'is_built_in',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_built_in" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    systemPrompt,
    icon,
    isBuiltIn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'personas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Persona> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('system_prompt')) {
      context.handle(
        _systemPromptMeta,
        systemPrompt.isAcceptableOrUnknown(
          data['system_prompt']!,
          _systemPromptMeta,
        ),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('is_built_in')) {
      context.handle(
        _isBuiltInMeta,
        isBuiltIn.isAcceptableOrUnknown(data['is_built_in']!, _isBuiltInMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Persona map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Persona(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      systemPrompt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}system_prompt'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      isBuiltIn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_built_in'],
      )!,
    );
  }

  @override
  $PersonasTable createAlias(String alias) {
    return $PersonasTable(attachedDatabase, alias);
  }
}

class Persona extends DataClass implements Insertable<Persona> {
  final String id;
  final String name;
  final String systemPrompt;
  final String icon;
  final bool isBuiltIn;
  const Persona({
    required this.id,
    required this.name,
    required this.systemPrompt,
    required this.icon,
    required this.isBuiltIn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['system_prompt'] = Variable<String>(systemPrompt);
    map['icon'] = Variable<String>(icon);
    map['is_built_in'] = Variable<bool>(isBuiltIn);
    return map;
  }

  PersonasCompanion toCompanion(bool nullToAbsent) {
    return PersonasCompanion(
      id: Value(id),
      name: Value(name),
      systemPrompt: Value(systemPrompt),
      icon: Value(icon),
      isBuiltIn: Value(isBuiltIn),
    );
  }

  factory Persona.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Persona(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      systemPrompt: serializer.fromJson<String>(json['systemPrompt']),
      icon: serializer.fromJson<String>(json['icon']),
      isBuiltIn: serializer.fromJson<bool>(json['isBuiltIn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'systemPrompt': serializer.toJson<String>(systemPrompt),
      'icon': serializer.toJson<String>(icon),
      'isBuiltIn': serializer.toJson<bool>(isBuiltIn),
    };
  }

  Persona copyWith({
    String? id,
    String? name,
    String? systemPrompt,
    String? icon,
    bool? isBuiltIn,
  }) => Persona(
    id: id ?? this.id,
    name: name ?? this.name,
    systemPrompt: systemPrompt ?? this.systemPrompt,
    icon: icon ?? this.icon,
    isBuiltIn: isBuiltIn ?? this.isBuiltIn,
  );
  Persona copyWithCompanion(PersonasCompanion data) {
    return Persona(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      systemPrompt: data.systemPrompt.present
          ? data.systemPrompt.value
          : this.systemPrompt,
      icon: data.icon.present ? data.icon.value : this.icon,
      isBuiltIn: data.isBuiltIn.present ? data.isBuiltIn.value : this.isBuiltIn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Persona(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('systemPrompt: $systemPrompt, ')
          ..write('icon: $icon, ')
          ..write('isBuiltIn: $isBuiltIn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, systemPrompt, icon, isBuiltIn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Persona &&
          other.id == this.id &&
          other.name == this.name &&
          other.systemPrompt == this.systemPrompt &&
          other.icon == this.icon &&
          other.isBuiltIn == this.isBuiltIn);
}

class PersonasCompanion extends UpdateCompanion<Persona> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> systemPrompt;
  final Value<String> icon;
  final Value<bool> isBuiltIn;
  final Value<int> rowid;
  const PersonasCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.systemPrompt = const Value.absent(),
    this.icon = const Value.absent(),
    this.isBuiltIn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PersonasCompanion.insert({
    required String id,
    required String name,
    this.systemPrompt = const Value.absent(),
    this.icon = const Value.absent(),
    this.isBuiltIn = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<Persona> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? systemPrompt,
    Expression<String>? icon,
    Expression<bool>? isBuiltIn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (systemPrompt != null) 'system_prompt': systemPrompt,
      if (icon != null) 'icon': icon,
      if (isBuiltIn != null) 'is_built_in': isBuiltIn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PersonasCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? systemPrompt,
    Value<String>? icon,
    Value<bool>? isBuiltIn,
    Value<int>? rowid,
  }) {
    return PersonasCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      systemPrompt: systemPrompt ?? this.systemPrompt,
      icon: icon ?? this.icon,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (systemPrompt.present) {
      map['system_prompt'] = Variable<String>(systemPrompt.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (isBuiltIn.present) {
      map['is_built_in'] = Variable<bool>(isBuiltIn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonasCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('systemPrompt: $systemPrompt, ')
          ..write('icon: $icon, ')
          ..write('isBuiltIn: $isBuiltIn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $McpServersTable extends McpServers
    with TableInfo<$McpServersTable, McpServer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $McpServersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transportMeta = const VerificationMeta(
    'transport',
  );
  @override
  late final GeneratedColumn<String> transport = GeneratedColumn<String>(
    'transport',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('streamableHttp'),
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _lastStatusMeta = const VerificationMeta(
    'lastStatus',
  );
  @override
  late final GeneratedColumn<String> lastStatus = GeneratedColumn<String>(
    'last_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('idle'),
  );
  static const VerificationMeta _toolConfirmationsMeta = const VerificationMeta(
    'toolConfirmations',
  );
  @override
  late final GeneratedColumn<String> toolConfirmations =
      GeneratedColumn<String>(
        'tool_confirmations',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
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
    id,
    name,
    transport,
    url,
    enabled,
    lastStatus,
    toolConfirmations,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mcp_servers';
  @override
  VerificationContext validateIntegrity(
    Insertable<McpServer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('transport')) {
      context.handle(
        _transportMeta,
        transport.isAcceptableOrUnknown(data['transport']!, _transportMeta),
      );
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('last_status')) {
      context.handle(
        _lastStatusMeta,
        lastStatus.isAcceptableOrUnknown(data['last_status']!, _lastStatusMeta),
      );
    }
    if (data.containsKey('tool_confirmations')) {
      context.handle(
        _toolConfirmationsMeta,
        toolConfirmations.isAcceptableOrUnknown(
          data['tool_confirmations']!,
          _toolConfirmationsMeta,
        ),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  McpServer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return McpServer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      transport: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transport'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      lastStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_status'],
      )!,
      toolConfirmations: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tool_confirmations'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $McpServersTable createAlias(String alias) {
    return $McpServersTable(attachedDatabase, alias);
  }
}

class McpServer extends DataClass implements Insertable<McpServer> {
  final String id;
  final String name;

  /// `streamableHttp` or `sse`.
  final String transport;
  final String url;
  final bool enabled;
  final String lastStatus;

  /// JSON object: toolName -> bool (true = confirm before running).
  final String toolConfirmations;
  final DateTime createdAt;
  const McpServer({
    required this.id,
    required this.name,
    required this.transport,
    required this.url,
    required this.enabled,
    required this.lastStatus,
    required this.toolConfirmations,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['transport'] = Variable<String>(transport);
    map['url'] = Variable<String>(url);
    map['enabled'] = Variable<bool>(enabled);
    map['last_status'] = Variable<String>(lastStatus);
    map['tool_confirmations'] = Variable<String>(toolConfirmations);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  McpServersCompanion toCompanion(bool nullToAbsent) {
    return McpServersCompanion(
      id: Value(id),
      name: Value(name),
      transport: Value(transport),
      url: Value(url),
      enabled: Value(enabled),
      lastStatus: Value(lastStatus),
      toolConfirmations: Value(toolConfirmations),
      createdAt: Value(createdAt),
    );
  }

  factory McpServer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return McpServer(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      transport: serializer.fromJson<String>(json['transport']),
      url: serializer.fromJson<String>(json['url']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      lastStatus: serializer.fromJson<String>(json['lastStatus']),
      toolConfirmations: serializer.fromJson<String>(json['toolConfirmations']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'transport': serializer.toJson<String>(transport),
      'url': serializer.toJson<String>(url),
      'enabled': serializer.toJson<bool>(enabled),
      'lastStatus': serializer.toJson<String>(lastStatus),
      'toolConfirmations': serializer.toJson<String>(toolConfirmations),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  McpServer copyWith({
    String? id,
    String? name,
    String? transport,
    String? url,
    bool? enabled,
    String? lastStatus,
    String? toolConfirmations,
    DateTime? createdAt,
  }) => McpServer(
    id: id ?? this.id,
    name: name ?? this.name,
    transport: transport ?? this.transport,
    url: url ?? this.url,
    enabled: enabled ?? this.enabled,
    lastStatus: lastStatus ?? this.lastStatus,
    toolConfirmations: toolConfirmations ?? this.toolConfirmations,
    createdAt: createdAt ?? this.createdAt,
  );
  McpServer copyWithCompanion(McpServersCompanion data) {
    return McpServer(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      transport: data.transport.present ? data.transport.value : this.transport,
      url: data.url.present ? data.url.value : this.url,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      lastStatus: data.lastStatus.present
          ? data.lastStatus.value
          : this.lastStatus,
      toolConfirmations: data.toolConfirmations.present
          ? data.toolConfirmations.value
          : this.toolConfirmations,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('McpServer(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('transport: $transport, ')
          ..write('url: $url, ')
          ..write('enabled: $enabled, ')
          ..write('lastStatus: $lastStatus, ')
          ..write('toolConfirmations: $toolConfirmations, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    transport,
    url,
    enabled,
    lastStatus,
    toolConfirmations,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is McpServer &&
          other.id == this.id &&
          other.name == this.name &&
          other.transport == this.transport &&
          other.url == this.url &&
          other.enabled == this.enabled &&
          other.lastStatus == this.lastStatus &&
          other.toolConfirmations == this.toolConfirmations &&
          other.createdAt == this.createdAt);
}

class McpServersCompanion extends UpdateCompanion<McpServer> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> transport;
  final Value<String> url;
  final Value<bool> enabled;
  final Value<String> lastStatus;
  final Value<String> toolConfirmations;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const McpServersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.transport = const Value.absent(),
    this.url = const Value.absent(),
    this.enabled = const Value.absent(),
    this.lastStatus = const Value.absent(),
    this.toolConfirmations = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  McpServersCompanion.insert({
    required String id,
    required String name,
    this.transport = const Value.absent(),
    required String url,
    this.enabled = const Value.absent(),
    this.lastStatus = const Value.absent(),
    this.toolConfirmations = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       url = Value(url),
       createdAt = Value(createdAt);
  static Insertable<McpServer> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? transport,
    Expression<String>? url,
    Expression<bool>? enabled,
    Expression<String>? lastStatus,
    Expression<String>? toolConfirmations,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (transport != null) 'transport': transport,
      if (url != null) 'url': url,
      if (enabled != null) 'enabled': enabled,
      if (lastStatus != null) 'last_status': lastStatus,
      if (toolConfirmations != null) 'tool_confirmations': toolConfirmations,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  McpServersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? transport,
    Value<String>? url,
    Value<bool>? enabled,
    Value<String>? lastStatus,
    Value<String>? toolConfirmations,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return McpServersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      transport: transport ?? this.transport,
      url: url ?? this.url,
      enabled: enabled ?? this.enabled,
      lastStatus: lastStatus ?? this.lastStatus,
      toolConfirmations: toolConfirmations ?? this.toolConfirmations,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (transport.present) {
      map['transport'] = Variable<String>(transport.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (lastStatus.present) {
      map['last_status'] = Variable<String>(lastStatus.value);
    }
    if (toolConfirmations.present) {
      map['tool_confirmations'] = Variable<String>(toolConfirmations.value);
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
    return (StringBuffer('McpServersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('transport: $transport, ')
          ..write('url: $url, ')
          ..write('enabled: $enabled, ')
          ..write('lastStatus: $lastStatus, ')
          ..write('toolConfirmations: $toolConfirmations, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProviderConfigsTable extends ProviderConfigs
    with TableInfo<$ProviderConfigsTable, ProviderConfig> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProviderConfigsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baseUrlMeta = const VerificationMeta(
    'baseUrl',
  );
  @override
  late final GeneratedColumn<String> baseUrl = GeneratedColumn<String>(
    'base_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _defaultModelMeta = const VerificationMeta(
    'defaultModel',
  );
  @override
  late final GeneratedColumn<String> defaultModel = GeneratedColumn<String>(
    'default_model',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _paramsJsonMeta = const VerificationMeta(
    'paramsJson',
  );
  @override
  late final GeneratedColumn<String> paramsJson = GeneratedColumn<String>(
    'params_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _hasKeyMeta = const VerificationMeta('hasKey');
  @override
  late final GeneratedColumn<bool> hasKey = GeneratedColumn<bool>(
    'has_key',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("has_key" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _priorityOrderMeta = const VerificationMeta(
    'priorityOrder',
  );
  @override
  late final GeneratedColumn<int> priorityOrder = GeneratedColumn<int>(
    'priority_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _supportsVisionMeta = const VerificationMeta(
    'supportsVision',
  );
  @override
  late final GeneratedColumn<bool> supportsVision = GeneratedColumn<bool>(
    'supports_vision',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supports_vision" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _supportsJsonSchemaMeta =
      const VerificationMeta('supportsJsonSchema');
  @override
  late final GeneratedColumn<bool> supportsJsonSchema = GeneratedColumn<bool>(
    'supports_json_schema',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("supports_json_schema" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _maxContextTokensMeta = const VerificationMeta(
    'maxContextTokens',
  );
  @override
  late final GeneratedColumn<int> maxContextTokens = GeneratedColumn<int>(
    'max_context_tokens',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(32768),
  );
  static const VerificationMeta _cooldownUntilEpochMeta =
      const VerificationMeta('cooldownUntilEpoch');
  @override
  late final GeneratedColumn<int> cooldownUntilEpoch = GeneratedColumn<int>(
    'cooldown_until_epoch',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
    id,
    type,
    name,
    baseUrl,
    defaultModel,
    paramsJson,
    isDefault,
    hasKey,
    priorityOrder,
    supportsVision,
    supportsJsonSchema,
    maxContextTokens,
    cooldownUntilEpoch,
    isEnabled,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'provider_configs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProviderConfig> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('base_url')) {
      context.handle(
        _baseUrlMeta,
        baseUrl.isAcceptableOrUnknown(data['base_url']!, _baseUrlMeta),
      );
    }
    if (data.containsKey('default_model')) {
      context.handle(
        _defaultModelMeta,
        defaultModel.isAcceptableOrUnknown(
          data['default_model']!,
          _defaultModelMeta,
        ),
      );
    }
    if (data.containsKey('params_json')) {
      context.handle(
        _paramsJsonMeta,
        paramsJson.isAcceptableOrUnknown(data['params_json']!, _paramsJsonMeta),
      );
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    }
    if (data.containsKey('has_key')) {
      context.handle(
        _hasKeyMeta,
        hasKey.isAcceptableOrUnknown(data['has_key']!, _hasKeyMeta),
      );
    }
    if (data.containsKey('priority_order')) {
      context.handle(
        _priorityOrderMeta,
        priorityOrder.isAcceptableOrUnknown(
          data['priority_order']!,
          _priorityOrderMeta,
        ),
      );
    }
    if (data.containsKey('supports_vision')) {
      context.handle(
        _supportsVisionMeta,
        supportsVision.isAcceptableOrUnknown(
          data['supports_vision']!,
          _supportsVisionMeta,
        ),
      );
    }
    if (data.containsKey('supports_json_schema')) {
      context.handle(
        _supportsJsonSchemaMeta,
        supportsJsonSchema.isAcceptableOrUnknown(
          data['supports_json_schema']!,
          _supportsJsonSchemaMeta,
        ),
      );
    }
    if (data.containsKey('max_context_tokens')) {
      context.handle(
        _maxContextTokensMeta,
        maxContextTokens.isAcceptableOrUnknown(
          data['max_context_tokens']!,
          _maxContextTokensMeta,
        ),
      );
    }
    if (data.containsKey('cooldown_until_epoch')) {
      context.handle(
        _cooldownUntilEpochMeta,
        cooldownUntilEpoch.isAcceptableOrUnknown(
          data['cooldown_until_epoch']!,
          _cooldownUntilEpochMeta,
        ),
      );
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProviderConfig map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProviderConfig(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      baseUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_url'],
      )!,
      defaultModel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_model'],
      )!,
      paramsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}params_json'],
      )!,
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
      hasKey: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_key'],
      )!,
      priorityOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority_order'],
      )!,
      supportsVision: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supports_vision'],
      )!,
      supportsJsonSchema: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}supports_json_schema'],
      )!,
      maxContextTokens: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_context_tokens'],
      )!,
      cooldownUntilEpoch: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cooldown_until_epoch'],
      )!,
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ProviderConfigsTable createAlias(String alias) {
    return $ProviderConfigsTable(attachedDatabase, alias);
  }
}

class ProviderConfig extends DataClass implements Insertable<ProviderConfig> {
  final String id;

  /// openai|anthropic|gemini|groq|openrouter|ollama|custom
  final String type;
  final String name;
  final String baseUrl;
  final String defaultModel;
  final String paramsJson;
  final bool isDefault;
  final bool hasKey;
  final int priorityOrder;
  final bool supportsVision;
  final bool supportsJsonSchema;
  final int maxContextTokens;
  final int cooldownUntilEpoch;
  final bool isEnabled;
  final DateTime createdAt;
  const ProviderConfig({
    required this.id,
    required this.type,
    required this.name,
    required this.baseUrl,
    required this.defaultModel,
    required this.paramsJson,
    required this.isDefault,
    required this.hasKey,
    required this.priorityOrder,
    required this.supportsVision,
    required this.supportsJsonSchema,
    required this.maxContextTokens,
    required this.cooldownUntilEpoch,
    required this.isEnabled,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['type'] = Variable<String>(type);
    map['name'] = Variable<String>(name);
    map['base_url'] = Variable<String>(baseUrl);
    map['default_model'] = Variable<String>(defaultModel);
    map['params_json'] = Variable<String>(paramsJson);
    map['is_default'] = Variable<bool>(isDefault);
    map['has_key'] = Variable<bool>(hasKey);
    map['priority_order'] = Variable<int>(priorityOrder);
    map['supports_vision'] = Variable<bool>(supportsVision);
    map['supports_json_schema'] = Variable<bool>(supportsJsonSchema);
    map['max_context_tokens'] = Variable<int>(maxContextTokens);
    map['cooldown_until_epoch'] = Variable<int>(cooldownUntilEpoch);
    map['is_enabled'] = Variable<bool>(isEnabled);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ProviderConfigsCompanion toCompanion(bool nullToAbsent) {
    return ProviderConfigsCompanion(
      id: Value(id),
      type: Value(type),
      name: Value(name),
      baseUrl: Value(baseUrl),
      defaultModel: Value(defaultModel),
      paramsJson: Value(paramsJson),
      isDefault: Value(isDefault),
      hasKey: Value(hasKey),
      priorityOrder: Value(priorityOrder),
      supportsVision: Value(supportsVision),
      supportsJsonSchema: Value(supportsJsonSchema),
      maxContextTokens: Value(maxContextTokens),
      cooldownUntilEpoch: Value(cooldownUntilEpoch),
      isEnabled: Value(isEnabled),
      createdAt: Value(createdAt),
    );
  }

  factory ProviderConfig.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProviderConfig(
      id: serializer.fromJson<String>(json['id']),
      type: serializer.fromJson<String>(json['type']),
      name: serializer.fromJson<String>(json['name']),
      baseUrl: serializer.fromJson<String>(json['baseUrl']),
      defaultModel: serializer.fromJson<String>(json['defaultModel']),
      paramsJson: serializer.fromJson<String>(json['paramsJson']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      hasKey: serializer.fromJson<bool>(json['hasKey']),
      priorityOrder: serializer.fromJson<int>(json['priorityOrder']),
      supportsVision: serializer.fromJson<bool>(json['supportsVision']),
      supportsJsonSchema: serializer.fromJson<bool>(json['supportsJsonSchema']),
      maxContextTokens: serializer.fromJson<int>(json['maxContextTokens']),
      cooldownUntilEpoch: serializer.fromJson<int>(json['cooldownUntilEpoch']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<String>(type),
      'name': serializer.toJson<String>(name),
      'baseUrl': serializer.toJson<String>(baseUrl),
      'defaultModel': serializer.toJson<String>(defaultModel),
      'paramsJson': serializer.toJson<String>(paramsJson),
      'isDefault': serializer.toJson<bool>(isDefault),
      'hasKey': serializer.toJson<bool>(hasKey),
      'priorityOrder': serializer.toJson<int>(priorityOrder),
      'supportsVision': serializer.toJson<bool>(supportsVision),
      'supportsJsonSchema': serializer.toJson<bool>(supportsJsonSchema),
      'maxContextTokens': serializer.toJson<int>(maxContextTokens),
      'cooldownUntilEpoch': serializer.toJson<int>(cooldownUntilEpoch),
      'isEnabled': serializer.toJson<bool>(isEnabled),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ProviderConfig copyWith({
    String? id,
    String? type,
    String? name,
    String? baseUrl,
    String? defaultModel,
    String? paramsJson,
    bool? isDefault,
    bool? hasKey,
    int? priorityOrder,
    bool? supportsVision,
    bool? supportsJsonSchema,
    int? maxContextTokens,
    int? cooldownUntilEpoch,
    bool? isEnabled,
    DateTime? createdAt,
  }) => ProviderConfig(
    id: id ?? this.id,
    type: type ?? this.type,
    name: name ?? this.name,
    baseUrl: baseUrl ?? this.baseUrl,
    defaultModel: defaultModel ?? this.defaultModel,
    paramsJson: paramsJson ?? this.paramsJson,
    isDefault: isDefault ?? this.isDefault,
    hasKey: hasKey ?? this.hasKey,
    priorityOrder: priorityOrder ?? this.priorityOrder,
    supportsVision: supportsVision ?? this.supportsVision,
    supportsJsonSchema: supportsJsonSchema ?? this.supportsJsonSchema,
    maxContextTokens: maxContextTokens ?? this.maxContextTokens,
    cooldownUntilEpoch: cooldownUntilEpoch ?? this.cooldownUntilEpoch,
    isEnabled: isEnabled ?? this.isEnabled,
    createdAt: createdAt ?? this.createdAt,
  );
  ProviderConfig copyWithCompanion(ProviderConfigsCompanion data) {
    return ProviderConfig(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      name: data.name.present ? data.name.value : this.name,
      baseUrl: data.baseUrl.present ? data.baseUrl.value : this.baseUrl,
      defaultModel: data.defaultModel.present
          ? data.defaultModel.value
          : this.defaultModel,
      paramsJson: data.paramsJson.present
          ? data.paramsJson.value
          : this.paramsJson,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      hasKey: data.hasKey.present ? data.hasKey.value : this.hasKey,
      priorityOrder: data.priorityOrder.present
          ? data.priorityOrder.value
          : this.priorityOrder,
      supportsVision: data.supportsVision.present
          ? data.supportsVision.value
          : this.supportsVision,
      supportsJsonSchema: data.supportsJsonSchema.present
          ? data.supportsJsonSchema.value
          : this.supportsJsonSchema,
      maxContextTokens: data.maxContextTokens.present
          ? data.maxContextTokens.value
          : this.maxContextTokens,
      cooldownUntilEpoch: data.cooldownUntilEpoch.present
          ? data.cooldownUntilEpoch.value
          : this.cooldownUntilEpoch,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProviderConfig(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('name: $name, ')
          ..write('baseUrl: $baseUrl, ')
          ..write('defaultModel: $defaultModel, ')
          ..write('paramsJson: $paramsJson, ')
          ..write('isDefault: $isDefault, ')
          ..write('hasKey: $hasKey, ')
          ..write('priorityOrder: $priorityOrder, ')
          ..write('supportsVision: $supportsVision, ')
          ..write('supportsJsonSchema: $supportsJsonSchema, ')
          ..write('maxContextTokens: $maxContextTokens, ')
          ..write('cooldownUntilEpoch: $cooldownUntilEpoch, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    name,
    baseUrl,
    defaultModel,
    paramsJson,
    isDefault,
    hasKey,
    priorityOrder,
    supportsVision,
    supportsJsonSchema,
    maxContextTokens,
    cooldownUntilEpoch,
    isEnabled,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProviderConfig &&
          other.id == this.id &&
          other.type == this.type &&
          other.name == this.name &&
          other.baseUrl == this.baseUrl &&
          other.defaultModel == this.defaultModel &&
          other.paramsJson == this.paramsJson &&
          other.isDefault == this.isDefault &&
          other.hasKey == this.hasKey &&
          other.priorityOrder == this.priorityOrder &&
          other.supportsVision == this.supportsVision &&
          other.supportsJsonSchema == this.supportsJsonSchema &&
          other.maxContextTokens == this.maxContextTokens &&
          other.cooldownUntilEpoch == this.cooldownUntilEpoch &&
          other.isEnabled == this.isEnabled &&
          other.createdAt == this.createdAt);
}

class ProviderConfigsCompanion extends UpdateCompanion<ProviderConfig> {
  final Value<String> id;
  final Value<String> type;
  final Value<String> name;
  final Value<String> baseUrl;
  final Value<String> defaultModel;
  final Value<String> paramsJson;
  final Value<bool> isDefault;
  final Value<bool> hasKey;
  final Value<int> priorityOrder;
  final Value<bool> supportsVision;
  final Value<bool> supportsJsonSchema;
  final Value<int> maxContextTokens;
  final Value<int> cooldownUntilEpoch;
  final Value<bool> isEnabled;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ProviderConfigsCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.name = const Value.absent(),
    this.baseUrl = const Value.absent(),
    this.defaultModel = const Value.absent(),
    this.paramsJson = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.hasKey = const Value.absent(),
    this.priorityOrder = const Value.absent(),
    this.supportsVision = const Value.absent(),
    this.supportsJsonSchema = const Value.absent(),
    this.maxContextTokens = const Value.absent(),
    this.cooldownUntilEpoch = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProviderConfigsCompanion.insert({
    required String id,
    required String type,
    required String name,
    this.baseUrl = const Value.absent(),
    this.defaultModel = const Value.absent(),
    this.paramsJson = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.hasKey = const Value.absent(),
    this.priorityOrder = const Value.absent(),
    this.supportsVision = const Value.absent(),
    this.supportsJsonSchema = const Value.absent(),
    this.maxContextTokens = const Value.absent(),
    this.cooldownUntilEpoch = const Value.absent(),
    this.isEnabled = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       type = Value(type),
       name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<ProviderConfig> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<String>? name,
    Expression<String>? baseUrl,
    Expression<String>? defaultModel,
    Expression<String>? paramsJson,
    Expression<bool>? isDefault,
    Expression<bool>? hasKey,
    Expression<int>? priorityOrder,
    Expression<bool>? supportsVision,
    Expression<bool>? supportsJsonSchema,
    Expression<int>? maxContextTokens,
    Expression<int>? cooldownUntilEpoch,
    Expression<bool>? isEnabled,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (name != null) 'name': name,
      if (baseUrl != null) 'base_url': baseUrl,
      if (defaultModel != null) 'default_model': defaultModel,
      if (paramsJson != null) 'params_json': paramsJson,
      if (isDefault != null) 'is_default': isDefault,
      if (hasKey != null) 'has_key': hasKey,
      if (priorityOrder != null) 'priority_order': priorityOrder,
      if (supportsVision != null) 'supports_vision': supportsVision,
      if (supportsJsonSchema != null)
        'supports_json_schema': supportsJsonSchema,
      if (maxContextTokens != null) 'max_context_tokens': maxContextTokens,
      if (cooldownUntilEpoch != null)
        'cooldown_until_epoch': cooldownUntilEpoch,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProviderConfigsCompanion copyWith({
    Value<String>? id,
    Value<String>? type,
    Value<String>? name,
    Value<String>? baseUrl,
    Value<String>? defaultModel,
    Value<String>? paramsJson,
    Value<bool>? isDefault,
    Value<bool>? hasKey,
    Value<int>? priorityOrder,
    Value<bool>? supportsVision,
    Value<bool>? supportsJsonSchema,
    Value<int>? maxContextTokens,
    Value<int>? cooldownUntilEpoch,
    Value<bool>? isEnabled,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ProviderConfigsCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      name: name ?? this.name,
      baseUrl: baseUrl ?? this.baseUrl,
      defaultModel: defaultModel ?? this.defaultModel,
      paramsJson: paramsJson ?? this.paramsJson,
      isDefault: isDefault ?? this.isDefault,
      hasKey: hasKey ?? this.hasKey,
      priorityOrder: priorityOrder ?? this.priorityOrder,
      supportsVision: supportsVision ?? this.supportsVision,
      supportsJsonSchema: supportsJsonSchema ?? this.supportsJsonSchema,
      maxContextTokens: maxContextTokens ?? this.maxContextTokens,
      cooldownUntilEpoch: cooldownUntilEpoch ?? this.cooldownUntilEpoch,
      isEnabled: isEnabled ?? this.isEnabled,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (baseUrl.present) {
      map['base_url'] = Variable<String>(baseUrl.value);
    }
    if (defaultModel.present) {
      map['default_model'] = Variable<String>(defaultModel.value);
    }
    if (paramsJson.present) {
      map['params_json'] = Variable<String>(paramsJson.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (hasKey.present) {
      map['has_key'] = Variable<bool>(hasKey.value);
    }
    if (priorityOrder.present) {
      map['priority_order'] = Variable<int>(priorityOrder.value);
    }
    if (supportsVision.present) {
      map['supports_vision'] = Variable<bool>(supportsVision.value);
    }
    if (supportsJsonSchema.present) {
      map['supports_json_schema'] = Variable<bool>(supportsJsonSchema.value);
    }
    if (maxContextTokens.present) {
      map['max_context_tokens'] = Variable<int>(maxContextTokens.value);
    }
    if (cooldownUntilEpoch.present) {
      map['cooldown_until_epoch'] = Variable<int>(cooldownUntilEpoch.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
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
    return (StringBuffer('ProviderConfigsCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('name: $name, ')
          ..write('baseUrl: $baseUrl, ')
          ..write('defaultModel: $defaultModel, ')
          ..write('paramsJson: $paramsJson, ')
          ..write('isDefault: $isDefault, ')
          ..write('hasKey: $hasKey, ')
          ..write('priorityOrder: $priorityOrder, ')
          ..write('supportsVision: $supportsVision, ')
          ..write('supportsJsonSchema: $supportsJsonSchema, ')
          ..write('maxContextTokens: $maxContextTokens, ')
          ..write('cooldownUntilEpoch: $cooldownUntilEpoch, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AgentRunsTable extends AgentRuns
    with TableInfo<$AgentRunsTable, AgentRun> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AgentRunsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _conversationIdMeta = const VerificationMeta(
    'conversationId',
  );
  @override
  late final GeneratedColumn<String> conversationId = GeneratedColumn<String>(
    'conversation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _triggerMessageIdMeta = const VerificationMeta(
    'triggerMessageId',
  );
  @override
  late final GeneratedColumn<String> triggerMessageId = GeneratedColumn<String>(
    'trigger_message_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('running'),
  );
  static const VerificationMeta _stepsJsonMeta = const VerificationMeta(
    'stepsJson',
  );
  @override
  late final GeneratedColumn<String> stepsJson = GeneratedColumn<String>(
    'steps_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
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
    id,
    conversationId,
    triggerMessageId,
    status,
    stepsJson,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'agent_runs';
  @override
  VerificationContext validateIntegrity(
    Insertable<AgentRun> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('conversation_id')) {
      context.handle(
        _conversationIdMeta,
        conversationId.isAcceptableOrUnknown(
          data['conversation_id']!,
          _conversationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conversationIdMeta);
    }
    if (data.containsKey('trigger_message_id')) {
      context.handle(
        _triggerMessageIdMeta,
        triggerMessageId.isAcceptableOrUnknown(
          data['trigger_message_id']!,
          _triggerMessageIdMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('steps_json')) {
      context.handle(
        _stepsJsonMeta,
        stepsJson.isAcceptableOrUnknown(data['steps_json']!, _stepsJsonMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AgentRun map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AgentRun(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      conversationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation_id'],
      )!,
      triggerMessageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trigger_message_id'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      stepsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}steps_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AgentRunsTable createAlias(String alias) {
    return $AgentRunsTable(attachedDatabase, alias);
  }
}

class AgentRun extends DataClass implements Insertable<AgentRun> {
  final String id;
  final String conversationId;
  final String? triggerMessageId;
  final String status;
  final String stepsJson;
  final DateTime createdAt;
  const AgentRun({
    required this.id,
    required this.conversationId,
    this.triggerMessageId,
    required this.status,
    required this.stepsJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['conversation_id'] = Variable<String>(conversationId);
    if (!nullToAbsent || triggerMessageId != null) {
      map['trigger_message_id'] = Variable<String>(triggerMessageId);
    }
    map['status'] = Variable<String>(status);
    map['steps_json'] = Variable<String>(stepsJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AgentRunsCompanion toCompanion(bool nullToAbsent) {
    return AgentRunsCompanion(
      id: Value(id),
      conversationId: Value(conversationId),
      triggerMessageId: triggerMessageId == null && nullToAbsent
          ? const Value.absent()
          : Value(triggerMessageId),
      status: Value(status),
      stepsJson: Value(stepsJson),
      createdAt: Value(createdAt),
    );
  }

  factory AgentRun.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AgentRun(
      id: serializer.fromJson<String>(json['id']),
      conversationId: serializer.fromJson<String>(json['conversationId']),
      triggerMessageId: serializer.fromJson<String?>(json['triggerMessageId']),
      status: serializer.fromJson<String>(json['status']),
      stepsJson: serializer.fromJson<String>(json['stepsJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'conversationId': serializer.toJson<String>(conversationId),
      'triggerMessageId': serializer.toJson<String?>(triggerMessageId),
      'status': serializer.toJson<String>(status),
      'stepsJson': serializer.toJson<String>(stepsJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AgentRun copyWith({
    String? id,
    String? conversationId,
    Value<String?> triggerMessageId = const Value.absent(),
    String? status,
    String? stepsJson,
    DateTime? createdAt,
  }) => AgentRun(
    id: id ?? this.id,
    conversationId: conversationId ?? this.conversationId,
    triggerMessageId: triggerMessageId.present
        ? triggerMessageId.value
        : this.triggerMessageId,
    status: status ?? this.status,
    stepsJson: stepsJson ?? this.stepsJson,
    createdAt: createdAt ?? this.createdAt,
  );
  AgentRun copyWithCompanion(AgentRunsCompanion data) {
    return AgentRun(
      id: data.id.present ? data.id.value : this.id,
      conversationId: data.conversationId.present
          ? data.conversationId.value
          : this.conversationId,
      triggerMessageId: data.triggerMessageId.present
          ? data.triggerMessageId.value
          : this.triggerMessageId,
      status: data.status.present ? data.status.value : this.status,
      stepsJson: data.stepsJson.present ? data.stepsJson.value : this.stepsJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AgentRun(')
          ..write('id: $id, ')
          ..write('conversationId: $conversationId, ')
          ..write('triggerMessageId: $triggerMessageId, ')
          ..write('status: $status, ')
          ..write('stepsJson: $stepsJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    conversationId,
    triggerMessageId,
    status,
    stepsJson,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AgentRun &&
          other.id == this.id &&
          other.conversationId == this.conversationId &&
          other.triggerMessageId == this.triggerMessageId &&
          other.status == this.status &&
          other.stepsJson == this.stepsJson &&
          other.createdAt == this.createdAt);
}

class AgentRunsCompanion extends UpdateCompanion<AgentRun> {
  final Value<String> id;
  final Value<String> conversationId;
  final Value<String?> triggerMessageId;
  final Value<String> status;
  final Value<String> stepsJson;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const AgentRunsCompanion({
    this.id = const Value.absent(),
    this.conversationId = const Value.absent(),
    this.triggerMessageId = const Value.absent(),
    this.status = const Value.absent(),
    this.stepsJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AgentRunsCompanion.insert({
    required String id,
    required String conversationId,
    this.triggerMessageId = const Value.absent(),
    this.status = const Value.absent(),
    this.stepsJson = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       conversationId = Value(conversationId),
       createdAt = Value(createdAt);
  static Insertable<AgentRun> custom({
    Expression<String>? id,
    Expression<String>? conversationId,
    Expression<String>? triggerMessageId,
    Expression<String>? status,
    Expression<String>? stepsJson,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (conversationId != null) 'conversation_id': conversationId,
      if (triggerMessageId != null) 'trigger_message_id': triggerMessageId,
      if (status != null) 'status': status,
      if (stepsJson != null) 'steps_json': stepsJson,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AgentRunsCompanion copyWith({
    Value<String>? id,
    Value<String>? conversationId,
    Value<String?>? triggerMessageId,
    Value<String>? status,
    Value<String>? stepsJson,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return AgentRunsCompanion(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      triggerMessageId: triggerMessageId ?? this.triggerMessageId,
      status: status ?? this.status,
      stepsJson: stepsJson ?? this.stepsJson,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (conversationId.present) {
      map['conversation_id'] = Variable<String>(conversationId.value);
    }
    if (triggerMessageId.present) {
      map['trigger_message_id'] = Variable<String>(triggerMessageId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (stepsJson.present) {
      map['steps_json'] = Variable<String>(stepsJson.value);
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
    return (StringBuffer('AgentRunsCompanion(')
          ..write('id: $id, ')
          ..write('conversationId: $conversationId, ')
          ..write('triggerMessageId: $triggerMessageId, ')
          ..write('status: $status, ')
          ..write('stepsJson: $stepsJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CompiledSkillsTable extends CompiledSkills
    with TableInfo<$CompiledSkillsTable, CompiledSkill> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CompiledSkillsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _skillIdMeta = const VerificationMeta(
    'skillId',
  );
  @override
  late final GeneratedColumn<String> skillId = GeneratedColumn<String>(
    'skill_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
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
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('LOCAL'),
  );
  static const VerificationMeta _targetPackageMeta = const VerificationMeta(
    'targetPackage',
  );
  @override
  late final GeneratedColumn<String> targetPackage = GeneratedColumn<String>(
    'target_package',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetVersionCodeMeta = const VerificationMeta(
    'targetVersionCode',
  );
  @override
  late final GeneratedColumn<int> targetVersionCode = GeneratedColumn<int>(
    'target_version_code',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _triggerExamplesJsonMeta =
      const VerificationMeta('triggerExamplesJson');
  @override
  late final GeneratedColumn<String> triggerExamplesJson =
      GeneratedColumn<String>(
        'trigger_examples_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _parametersSchemaJsonMeta =
      const VerificationMeta('parametersSchemaJson');
  @override
  late final GeneratedColumn<String> parametersSchemaJson =
      GeneratedColumn<String>(
        'parameters_schema_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _actionGraphJsonMeta = const VerificationMeta(
    'actionGraphJson',
  );
  @override
  late final GeneratedColumn<String> actionGraphJson = GeneratedColumn<String>(
    'action_graph_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _webhookConfigJsonMeta = const VerificationMeta(
    'webhookConfigJson',
  );
  @override
  late final GeneratedColumn<String> webhookConfigJson =
      GeneratedColumn<String>(
        'webhook_config_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _avgLlmCallsMeta = const VerificationMeta(
    'avgLlmCalls',
  );
  @override
  late final GeneratedColumn<double> avgLlmCalls = GeneratedColumn<double>(
    'avg_llm_calls',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _executionCountMeta = const VerificationMeta(
    'executionCount',
  );
  @override
  late final GeneratedColumn<int> executionCount = GeneratedColumn<int>(
    'execution_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _consecutiveFailuresMeta =
      const VerificationMeta('consecutiveFailures');
  @override
  late final GeneratedColumn<int> consecutiveFailures = GeneratedColumn<int>(
    'consecutive_failures',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastExecutedAtMeta = const VerificationMeta(
    'lastExecutedAt',
  );
  @override
  late final GeneratedColumn<int> lastExecutedAt = GeneratedColumn<int>(
    'last_executed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    skillId,
    name,
    description,
    source,
    targetPackage,
    targetVersionCode,
    triggerExamplesJson,
    parametersSchemaJson,
    actionGraphJson,
    webhookConfigJson,
    avgLlmCalls,
    executionCount,
    consecutiveFailures,
    lastExecutedAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'compiled_skills';
  @override
  VerificationContext validateIntegrity(
    Insertable<CompiledSkill> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('skill_id')) {
      context.handle(
        _skillIdMeta,
        skillId.isAcceptableOrUnknown(data['skill_id']!, _skillIdMeta),
      );
    } else if (isInserting) {
      context.missing(_skillIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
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
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('target_package')) {
      context.handle(
        _targetPackageMeta,
        targetPackage.isAcceptableOrUnknown(
          data['target_package']!,
          _targetPackageMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetPackageMeta);
    }
    if (data.containsKey('target_version_code')) {
      context.handle(
        _targetVersionCodeMeta,
        targetVersionCode.isAcceptableOrUnknown(
          data['target_version_code']!,
          _targetVersionCodeMeta,
        ),
      );
    }
    if (data.containsKey('trigger_examples_json')) {
      context.handle(
        _triggerExamplesJsonMeta,
        triggerExamplesJson.isAcceptableOrUnknown(
          data['trigger_examples_json']!,
          _triggerExamplesJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_triggerExamplesJsonMeta);
    }
    if (data.containsKey('parameters_schema_json')) {
      context.handle(
        _parametersSchemaJsonMeta,
        parametersSchemaJson.isAcceptableOrUnknown(
          data['parameters_schema_json']!,
          _parametersSchemaJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_parametersSchemaJsonMeta);
    }
    if (data.containsKey('action_graph_json')) {
      context.handle(
        _actionGraphJsonMeta,
        actionGraphJson.isAcceptableOrUnknown(
          data['action_graph_json']!,
          _actionGraphJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_actionGraphJsonMeta);
    }
    if (data.containsKey('webhook_config_json')) {
      context.handle(
        _webhookConfigJsonMeta,
        webhookConfigJson.isAcceptableOrUnknown(
          data['webhook_config_json']!,
          _webhookConfigJsonMeta,
        ),
      );
    }
    if (data.containsKey('avg_llm_calls')) {
      context.handle(
        _avgLlmCallsMeta,
        avgLlmCalls.isAcceptableOrUnknown(
          data['avg_llm_calls']!,
          _avgLlmCallsMeta,
        ),
      );
    }
    if (data.containsKey('execution_count')) {
      context.handle(
        _executionCountMeta,
        executionCount.isAcceptableOrUnknown(
          data['execution_count']!,
          _executionCountMeta,
        ),
      );
    }
    if (data.containsKey('consecutive_failures')) {
      context.handle(
        _consecutiveFailuresMeta,
        consecutiveFailures.isAcceptableOrUnknown(
          data['consecutive_failures']!,
          _consecutiveFailuresMeta,
        ),
      );
    }
    if (data.containsKey('last_executed_at')) {
      context.handle(
        _lastExecutedAtMeta,
        lastExecutedAt.isAcceptableOrUnknown(
          data['last_executed_at']!,
          _lastExecutedAtMeta,
        ),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {skillId};
  @override
  CompiledSkill map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CompiledSkill(
      skillId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}skill_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      targetPackage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_package'],
      )!,
      targetVersionCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_version_code'],
      ),
      triggerExamplesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trigger_examples_json'],
      )!,
      parametersSchemaJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parameters_schema_json'],
      )!,
      actionGraphJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action_graph_json'],
      )!,
      webhookConfigJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}webhook_config_json'],
      ),
      avgLlmCalls: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}avg_llm_calls'],
      )!,
      executionCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}execution_count'],
      )!,
      consecutiveFailures: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}consecutive_failures'],
      )!,
      lastExecutedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_executed_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CompiledSkillsTable createAlias(String alias) {
    return $CompiledSkillsTable(attachedDatabase, alias);
  }
}

class CompiledSkill extends DataClass implements Insertable<CompiledSkill> {
  final String skillId;
  final String name;
  final String description;
  final String source;
  final String targetPackage;
  final int? targetVersionCode;
  final String triggerExamplesJson;
  final String parametersSchemaJson;
  final String actionGraphJson;
  final String? webhookConfigJson;
  final double avgLlmCalls;
  final int executionCount;
  final int consecutiveFailures;
  final int? lastExecutedAt;
  final int createdAt;
  const CompiledSkill({
    required this.skillId,
    required this.name,
    required this.description,
    required this.source,
    required this.targetPackage,
    this.targetVersionCode,
    required this.triggerExamplesJson,
    required this.parametersSchemaJson,
    required this.actionGraphJson,
    this.webhookConfigJson,
    required this.avgLlmCalls,
    required this.executionCount,
    required this.consecutiveFailures,
    this.lastExecutedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['skill_id'] = Variable<String>(skillId);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['source'] = Variable<String>(source);
    map['target_package'] = Variable<String>(targetPackage);
    if (!nullToAbsent || targetVersionCode != null) {
      map['target_version_code'] = Variable<int>(targetVersionCode);
    }
    map['trigger_examples_json'] = Variable<String>(triggerExamplesJson);
    map['parameters_schema_json'] = Variable<String>(parametersSchemaJson);
    map['action_graph_json'] = Variable<String>(actionGraphJson);
    if (!nullToAbsent || webhookConfigJson != null) {
      map['webhook_config_json'] = Variable<String>(webhookConfigJson);
    }
    map['avg_llm_calls'] = Variable<double>(avgLlmCalls);
    map['execution_count'] = Variable<int>(executionCount);
    map['consecutive_failures'] = Variable<int>(consecutiveFailures);
    if (!nullToAbsent || lastExecutedAt != null) {
      map['last_executed_at'] = Variable<int>(lastExecutedAt);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  CompiledSkillsCompanion toCompanion(bool nullToAbsent) {
    return CompiledSkillsCompanion(
      skillId: Value(skillId),
      name: Value(name),
      description: Value(description),
      source: Value(source),
      targetPackage: Value(targetPackage),
      targetVersionCode: targetVersionCode == null && nullToAbsent
          ? const Value.absent()
          : Value(targetVersionCode),
      triggerExamplesJson: Value(triggerExamplesJson),
      parametersSchemaJson: Value(parametersSchemaJson),
      actionGraphJson: Value(actionGraphJson),
      webhookConfigJson: webhookConfigJson == null && nullToAbsent
          ? const Value.absent()
          : Value(webhookConfigJson),
      avgLlmCalls: Value(avgLlmCalls),
      executionCount: Value(executionCount),
      consecutiveFailures: Value(consecutiveFailures),
      lastExecutedAt: lastExecutedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastExecutedAt),
      createdAt: Value(createdAt),
    );
  }

  factory CompiledSkill.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CompiledSkill(
      skillId: serializer.fromJson<String>(json['skillId']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      source: serializer.fromJson<String>(json['source']),
      targetPackage: serializer.fromJson<String>(json['targetPackage']),
      targetVersionCode: serializer.fromJson<int?>(json['targetVersionCode']),
      triggerExamplesJson: serializer.fromJson<String>(
        json['triggerExamplesJson'],
      ),
      parametersSchemaJson: serializer.fromJson<String>(
        json['parametersSchemaJson'],
      ),
      actionGraphJson: serializer.fromJson<String>(json['actionGraphJson']),
      webhookConfigJson: serializer.fromJson<String?>(
        json['webhookConfigJson'],
      ),
      avgLlmCalls: serializer.fromJson<double>(json['avgLlmCalls']),
      executionCount: serializer.fromJson<int>(json['executionCount']),
      consecutiveFailures: serializer.fromJson<int>(
        json['consecutiveFailures'],
      ),
      lastExecutedAt: serializer.fromJson<int?>(json['lastExecutedAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'skillId': serializer.toJson<String>(skillId),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'source': serializer.toJson<String>(source),
      'targetPackage': serializer.toJson<String>(targetPackage),
      'targetVersionCode': serializer.toJson<int?>(targetVersionCode),
      'triggerExamplesJson': serializer.toJson<String>(triggerExamplesJson),
      'parametersSchemaJson': serializer.toJson<String>(parametersSchemaJson),
      'actionGraphJson': serializer.toJson<String>(actionGraphJson),
      'webhookConfigJson': serializer.toJson<String?>(webhookConfigJson),
      'avgLlmCalls': serializer.toJson<double>(avgLlmCalls),
      'executionCount': serializer.toJson<int>(executionCount),
      'consecutiveFailures': serializer.toJson<int>(consecutiveFailures),
      'lastExecutedAt': serializer.toJson<int?>(lastExecutedAt),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  CompiledSkill copyWith({
    String? skillId,
    String? name,
    String? description,
    String? source,
    String? targetPackage,
    Value<int?> targetVersionCode = const Value.absent(),
    String? triggerExamplesJson,
    String? parametersSchemaJson,
    String? actionGraphJson,
    Value<String?> webhookConfigJson = const Value.absent(),
    double? avgLlmCalls,
    int? executionCount,
    int? consecutiveFailures,
    Value<int?> lastExecutedAt = const Value.absent(),
    int? createdAt,
  }) => CompiledSkill(
    skillId: skillId ?? this.skillId,
    name: name ?? this.name,
    description: description ?? this.description,
    source: source ?? this.source,
    targetPackage: targetPackage ?? this.targetPackage,
    targetVersionCode: targetVersionCode.present
        ? targetVersionCode.value
        : this.targetVersionCode,
    triggerExamplesJson: triggerExamplesJson ?? this.triggerExamplesJson,
    parametersSchemaJson: parametersSchemaJson ?? this.parametersSchemaJson,
    actionGraphJson: actionGraphJson ?? this.actionGraphJson,
    webhookConfigJson: webhookConfigJson.present
        ? webhookConfigJson.value
        : this.webhookConfigJson,
    avgLlmCalls: avgLlmCalls ?? this.avgLlmCalls,
    executionCount: executionCount ?? this.executionCount,
    consecutiveFailures: consecutiveFailures ?? this.consecutiveFailures,
    lastExecutedAt: lastExecutedAt.present
        ? lastExecutedAt.value
        : this.lastExecutedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  CompiledSkill copyWithCompanion(CompiledSkillsCompanion data) {
    return CompiledSkill(
      skillId: data.skillId.present ? data.skillId.value : this.skillId,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      source: data.source.present ? data.source.value : this.source,
      targetPackage: data.targetPackage.present
          ? data.targetPackage.value
          : this.targetPackage,
      targetVersionCode: data.targetVersionCode.present
          ? data.targetVersionCode.value
          : this.targetVersionCode,
      triggerExamplesJson: data.triggerExamplesJson.present
          ? data.triggerExamplesJson.value
          : this.triggerExamplesJson,
      parametersSchemaJson: data.parametersSchemaJson.present
          ? data.parametersSchemaJson.value
          : this.parametersSchemaJson,
      actionGraphJson: data.actionGraphJson.present
          ? data.actionGraphJson.value
          : this.actionGraphJson,
      webhookConfigJson: data.webhookConfigJson.present
          ? data.webhookConfigJson.value
          : this.webhookConfigJson,
      avgLlmCalls: data.avgLlmCalls.present
          ? data.avgLlmCalls.value
          : this.avgLlmCalls,
      executionCount: data.executionCount.present
          ? data.executionCount.value
          : this.executionCount,
      consecutiveFailures: data.consecutiveFailures.present
          ? data.consecutiveFailures.value
          : this.consecutiveFailures,
      lastExecutedAt: data.lastExecutedAt.present
          ? data.lastExecutedAt.value
          : this.lastExecutedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CompiledSkill(')
          ..write('skillId: $skillId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('source: $source, ')
          ..write('targetPackage: $targetPackage, ')
          ..write('targetVersionCode: $targetVersionCode, ')
          ..write('triggerExamplesJson: $triggerExamplesJson, ')
          ..write('parametersSchemaJson: $parametersSchemaJson, ')
          ..write('actionGraphJson: $actionGraphJson, ')
          ..write('webhookConfigJson: $webhookConfigJson, ')
          ..write('avgLlmCalls: $avgLlmCalls, ')
          ..write('executionCount: $executionCount, ')
          ..write('consecutiveFailures: $consecutiveFailures, ')
          ..write('lastExecutedAt: $lastExecutedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    skillId,
    name,
    description,
    source,
    targetPackage,
    targetVersionCode,
    triggerExamplesJson,
    parametersSchemaJson,
    actionGraphJson,
    webhookConfigJson,
    avgLlmCalls,
    executionCount,
    consecutiveFailures,
    lastExecutedAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CompiledSkill &&
          other.skillId == this.skillId &&
          other.name == this.name &&
          other.description == this.description &&
          other.source == this.source &&
          other.targetPackage == this.targetPackage &&
          other.targetVersionCode == this.targetVersionCode &&
          other.triggerExamplesJson == this.triggerExamplesJson &&
          other.parametersSchemaJson == this.parametersSchemaJson &&
          other.actionGraphJson == this.actionGraphJson &&
          other.webhookConfigJson == this.webhookConfigJson &&
          other.avgLlmCalls == this.avgLlmCalls &&
          other.executionCount == this.executionCount &&
          other.consecutiveFailures == this.consecutiveFailures &&
          other.lastExecutedAt == this.lastExecutedAt &&
          other.createdAt == this.createdAt);
}

class CompiledSkillsCompanion extends UpdateCompanion<CompiledSkill> {
  final Value<String> skillId;
  final Value<String> name;
  final Value<String> description;
  final Value<String> source;
  final Value<String> targetPackage;
  final Value<int?> targetVersionCode;
  final Value<String> triggerExamplesJson;
  final Value<String> parametersSchemaJson;
  final Value<String> actionGraphJson;
  final Value<String?> webhookConfigJson;
  final Value<double> avgLlmCalls;
  final Value<int> executionCount;
  final Value<int> consecutiveFailures;
  final Value<int?> lastExecutedAt;
  final Value<int> createdAt;
  final Value<int> rowid;
  const CompiledSkillsCompanion({
    this.skillId = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.source = const Value.absent(),
    this.targetPackage = const Value.absent(),
    this.targetVersionCode = const Value.absent(),
    this.triggerExamplesJson = const Value.absent(),
    this.parametersSchemaJson = const Value.absent(),
    this.actionGraphJson = const Value.absent(),
    this.webhookConfigJson = const Value.absent(),
    this.avgLlmCalls = const Value.absent(),
    this.executionCount = const Value.absent(),
    this.consecutiveFailures = const Value.absent(),
    this.lastExecutedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CompiledSkillsCompanion.insert({
    required String skillId,
    required String name,
    required String description,
    this.source = const Value.absent(),
    required String targetPackage,
    this.targetVersionCode = const Value.absent(),
    required String triggerExamplesJson,
    required String parametersSchemaJson,
    required String actionGraphJson,
    this.webhookConfigJson = const Value.absent(),
    this.avgLlmCalls = const Value.absent(),
    this.executionCount = const Value.absent(),
    this.consecutiveFailures = const Value.absent(),
    this.lastExecutedAt = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : skillId = Value(skillId),
       name = Value(name),
       description = Value(description),
       targetPackage = Value(targetPackage),
       triggerExamplesJson = Value(triggerExamplesJson),
       parametersSchemaJson = Value(parametersSchemaJson),
       actionGraphJson = Value(actionGraphJson),
       createdAt = Value(createdAt);
  static Insertable<CompiledSkill> custom({
    Expression<String>? skillId,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? source,
    Expression<String>? targetPackage,
    Expression<int>? targetVersionCode,
    Expression<String>? triggerExamplesJson,
    Expression<String>? parametersSchemaJson,
    Expression<String>? actionGraphJson,
    Expression<String>? webhookConfigJson,
    Expression<double>? avgLlmCalls,
    Expression<int>? executionCount,
    Expression<int>? consecutiveFailures,
    Expression<int>? lastExecutedAt,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (skillId != null) 'skill_id': skillId,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (source != null) 'source': source,
      if (targetPackage != null) 'target_package': targetPackage,
      if (targetVersionCode != null) 'target_version_code': targetVersionCode,
      if (triggerExamplesJson != null)
        'trigger_examples_json': triggerExamplesJson,
      if (parametersSchemaJson != null)
        'parameters_schema_json': parametersSchemaJson,
      if (actionGraphJson != null) 'action_graph_json': actionGraphJson,
      if (webhookConfigJson != null) 'webhook_config_json': webhookConfigJson,
      if (avgLlmCalls != null) 'avg_llm_calls': avgLlmCalls,
      if (executionCount != null) 'execution_count': executionCount,
      if (consecutiveFailures != null)
        'consecutive_failures': consecutiveFailures,
      if (lastExecutedAt != null) 'last_executed_at': lastExecutedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CompiledSkillsCompanion copyWith({
    Value<String>? skillId,
    Value<String>? name,
    Value<String>? description,
    Value<String>? source,
    Value<String>? targetPackage,
    Value<int?>? targetVersionCode,
    Value<String>? triggerExamplesJson,
    Value<String>? parametersSchemaJson,
    Value<String>? actionGraphJson,
    Value<String?>? webhookConfigJson,
    Value<double>? avgLlmCalls,
    Value<int>? executionCount,
    Value<int>? consecutiveFailures,
    Value<int?>? lastExecutedAt,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return CompiledSkillsCompanion(
      skillId: skillId ?? this.skillId,
      name: name ?? this.name,
      description: description ?? this.description,
      source: source ?? this.source,
      targetPackage: targetPackage ?? this.targetPackage,
      targetVersionCode: targetVersionCode ?? this.targetVersionCode,
      triggerExamplesJson: triggerExamplesJson ?? this.triggerExamplesJson,
      parametersSchemaJson: parametersSchemaJson ?? this.parametersSchemaJson,
      actionGraphJson: actionGraphJson ?? this.actionGraphJson,
      webhookConfigJson: webhookConfigJson ?? this.webhookConfigJson,
      avgLlmCalls: avgLlmCalls ?? this.avgLlmCalls,
      executionCount: executionCount ?? this.executionCount,
      consecutiveFailures: consecutiveFailures ?? this.consecutiveFailures,
      lastExecutedAt: lastExecutedAt ?? this.lastExecutedAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (skillId.present) {
      map['skill_id'] = Variable<String>(skillId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (targetPackage.present) {
      map['target_package'] = Variable<String>(targetPackage.value);
    }
    if (targetVersionCode.present) {
      map['target_version_code'] = Variable<int>(targetVersionCode.value);
    }
    if (triggerExamplesJson.present) {
      map['trigger_examples_json'] = Variable<String>(
        triggerExamplesJson.value,
      );
    }
    if (parametersSchemaJson.present) {
      map['parameters_schema_json'] = Variable<String>(
        parametersSchemaJson.value,
      );
    }
    if (actionGraphJson.present) {
      map['action_graph_json'] = Variable<String>(actionGraphJson.value);
    }
    if (webhookConfigJson.present) {
      map['webhook_config_json'] = Variable<String>(webhookConfigJson.value);
    }
    if (avgLlmCalls.present) {
      map['avg_llm_calls'] = Variable<double>(avgLlmCalls.value);
    }
    if (executionCount.present) {
      map['execution_count'] = Variable<int>(executionCount.value);
    }
    if (consecutiveFailures.present) {
      map['consecutive_failures'] = Variable<int>(consecutiveFailures.value);
    }
    if (lastExecutedAt.present) {
      map['last_executed_at'] = Variable<int>(lastExecutedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CompiledSkillsCompanion(')
          ..write('skillId: $skillId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('source: $source, ')
          ..write('targetPackage: $targetPackage, ')
          ..write('targetVersionCode: $targetVersionCode, ')
          ..write('triggerExamplesJson: $triggerExamplesJson, ')
          ..write('parametersSchemaJson: $parametersSchemaJson, ')
          ..write('actionGraphJson: $actionGraphJson, ')
          ..write('webhookConfigJson: $webhookConfigJson, ')
          ..write('avgLlmCalls: $avgLlmCalls, ')
          ..write('executionCount: $executionCount, ')
          ..write('consecutiveFailures: $consecutiveFailures, ')
          ..write('lastExecutedAt: $lastExecutedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExecutionTracesTable extends ExecutionTraces
    with TableInfo<$ExecutionTracesTable, ExecutionTrace> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExecutionTracesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _traceIdMeta = const VerificationMeta(
    'traceId',
  );
  @override
  late final GeneratedColumn<String> traceId = GeneratedColumn<String>(
    'trace_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _normalizedIntentMeta = const VerificationMeta(
    'normalizedIntent',
  );
  @override
  late final GeneratedColumn<String> normalizedIntent = GeneratedColumn<String>(
    'normalized_intent',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _intentFingerprintMeta = const VerificationMeta(
    'intentFingerprint',
  );
  @override
  late final GeneratedColumn<String> intentFingerprint =
      GeneratedColumn<String>(
        'intent_fingerprint',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _primaryPackageMeta = const VerificationMeta(
    'primaryPackage',
  );
  @override
  late final GeneratedColumn<String> primaryPackage = GeneratedColumn<String>(
    'primary_package',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appVersionCodeMeta = const VerificationMeta(
    'appVersionCode',
  );
  @override
  late final GeneratedColumn<int> appVersionCode = GeneratedColumn<int>(
    'app_version_code',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stepsJsonMeta = const VerificationMeta(
    'stepsJson',
  );
  @override
  late final GeneratedColumn<String> stepsJson = GeneratedColumn<String>(
    'steps_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _llmCallsUsedMeta = const VerificationMeta(
    'llmCallsUsed',
  );
  @override
  late final GeneratedColumn<int> llmCallsUsed = GeneratedColumn<int>(
    'llm_calls_used',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _compiledSkillIdMeta = const VerificationMeta(
    'compiledSkillId',
  );
  @override
  late final GeneratedColumn<String> compiledSkillId = GeneratedColumn<String>(
    'compiled_skill_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _uploadedAnonymouslyMeta =
      const VerificationMeta('uploadedAnonymously');
  @override
  late final GeneratedColumn<bool> uploadedAnonymously = GeneratedColumn<bool>(
    'uploaded_anonymously',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("uploaded_anonymously" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    traceId,
    normalizedIntent,
    intentFingerprint,
    primaryPackage,
    appVersionCode,
    stepsJson,
    llmCallsUsed,
    status,
    compiledSkillId,
    uploadedAnonymously,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'execution_traces';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExecutionTrace> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('trace_id')) {
      context.handle(
        _traceIdMeta,
        traceId.isAcceptableOrUnknown(data['trace_id']!, _traceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_traceIdMeta);
    }
    if (data.containsKey('normalized_intent')) {
      context.handle(
        _normalizedIntentMeta,
        normalizedIntent.isAcceptableOrUnknown(
          data['normalized_intent']!,
          _normalizedIntentMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedIntentMeta);
    }
    if (data.containsKey('intent_fingerprint')) {
      context.handle(
        _intentFingerprintMeta,
        intentFingerprint.isAcceptableOrUnknown(
          data['intent_fingerprint']!,
          _intentFingerprintMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_intentFingerprintMeta);
    }
    if (data.containsKey('primary_package')) {
      context.handle(
        _primaryPackageMeta,
        primaryPackage.isAcceptableOrUnknown(
          data['primary_package']!,
          _primaryPackageMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_primaryPackageMeta);
    }
    if (data.containsKey('app_version_code')) {
      context.handle(
        _appVersionCodeMeta,
        appVersionCode.isAcceptableOrUnknown(
          data['app_version_code']!,
          _appVersionCodeMeta,
        ),
      );
    }
    if (data.containsKey('steps_json')) {
      context.handle(
        _stepsJsonMeta,
        stepsJson.isAcceptableOrUnknown(data['steps_json']!, _stepsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_stepsJsonMeta);
    }
    if (data.containsKey('llm_calls_used')) {
      context.handle(
        _llmCallsUsedMeta,
        llmCallsUsed.isAcceptableOrUnknown(
          data['llm_calls_used']!,
          _llmCallsUsedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_llmCallsUsedMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('compiled_skill_id')) {
      context.handle(
        _compiledSkillIdMeta,
        compiledSkillId.isAcceptableOrUnknown(
          data['compiled_skill_id']!,
          _compiledSkillIdMeta,
        ),
      );
    }
    if (data.containsKey('uploaded_anonymously')) {
      context.handle(
        _uploadedAnonymouslyMeta,
        uploadedAnonymously.isAcceptableOrUnknown(
          data['uploaded_anonymously']!,
          _uploadedAnonymouslyMeta,
        ),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {traceId};
  @override
  ExecutionTrace map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExecutionTrace(
      traceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trace_id'],
      )!,
      normalizedIntent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_intent'],
      )!,
      intentFingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}intent_fingerprint'],
      )!,
      primaryPackage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}primary_package'],
      )!,
      appVersionCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}app_version_code'],
      ),
      stepsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}steps_json'],
      )!,
      llmCallsUsed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}llm_calls_used'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      compiledSkillId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}compiled_skill_id'],
      ),
      uploadedAnonymously: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}uploaded_anonymously'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ExecutionTracesTable createAlias(String alias) {
    return $ExecutionTracesTable(attachedDatabase, alias);
  }
}

class ExecutionTrace extends DataClass implements Insertable<ExecutionTrace> {
  final String traceId;
  final String normalizedIntent;
  final String intentFingerprint;
  final String primaryPackage;
  final int? appVersionCode;
  final String stepsJson;
  final int llmCallsUsed;
  final String status;
  final String? compiledSkillId;
  final bool uploadedAnonymously;
  final int createdAt;
  const ExecutionTrace({
    required this.traceId,
    required this.normalizedIntent,
    required this.intentFingerprint,
    required this.primaryPackage,
    this.appVersionCode,
    required this.stepsJson,
    required this.llmCallsUsed,
    required this.status,
    this.compiledSkillId,
    required this.uploadedAnonymously,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['trace_id'] = Variable<String>(traceId);
    map['normalized_intent'] = Variable<String>(normalizedIntent);
    map['intent_fingerprint'] = Variable<String>(intentFingerprint);
    map['primary_package'] = Variable<String>(primaryPackage);
    if (!nullToAbsent || appVersionCode != null) {
      map['app_version_code'] = Variable<int>(appVersionCode);
    }
    map['steps_json'] = Variable<String>(stepsJson);
    map['llm_calls_used'] = Variable<int>(llmCallsUsed);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || compiledSkillId != null) {
      map['compiled_skill_id'] = Variable<String>(compiledSkillId);
    }
    map['uploaded_anonymously'] = Variable<bool>(uploadedAnonymously);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  ExecutionTracesCompanion toCompanion(bool nullToAbsent) {
    return ExecutionTracesCompanion(
      traceId: Value(traceId),
      normalizedIntent: Value(normalizedIntent),
      intentFingerprint: Value(intentFingerprint),
      primaryPackage: Value(primaryPackage),
      appVersionCode: appVersionCode == null && nullToAbsent
          ? const Value.absent()
          : Value(appVersionCode),
      stepsJson: Value(stepsJson),
      llmCallsUsed: Value(llmCallsUsed),
      status: Value(status),
      compiledSkillId: compiledSkillId == null && nullToAbsent
          ? const Value.absent()
          : Value(compiledSkillId),
      uploadedAnonymously: Value(uploadedAnonymously),
      createdAt: Value(createdAt),
    );
  }

  factory ExecutionTrace.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExecutionTrace(
      traceId: serializer.fromJson<String>(json['traceId']),
      normalizedIntent: serializer.fromJson<String>(json['normalizedIntent']),
      intentFingerprint: serializer.fromJson<String>(json['intentFingerprint']),
      primaryPackage: serializer.fromJson<String>(json['primaryPackage']),
      appVersionCode: serializer.fromJson<int?>(json['appVersionCode']),
      stepsJson: serializer.fromJson<String>(json['stepsJson']),
      llmCallsUsed: serializer.fromJson<int>(json['llmCallsUsed']),
      status: serializer.fromJson<String>(json['status']),
      compiledSkillId: serializer.fromJson<String?>(json['compiledSkillId']),
      uploadedAnonymously: serializer.fromJson<bool>(
        json['uploadedAnonymously'],
      ),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'traceId': serializer.toJson<String>(traceId),
      'normalizedIntent': serializer.toJson<String>(normalizedIntent),
      'intentFingerprint': serializer.toJson<String>(intentFingerprint),
      'primaryPackage': serializer.toJson<String>(primaryPackage),
      'appVersionCode': serializer.toJson<int?>(appVersionCode),
      'stepsJson': serializer.toJson<String>(stepsJson),
      'llmCallsUsed': serializer.toJson<int>(llmCallsUsed),
      'status': serializer.toJson<String>(status),
      'compiledSkillId': serializer.toJson<String?>(compiledSkillId),
      'uploadedAnonymously': serializer.toJson<bool>(uploadedAnonymously),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  ExecutionTrace copyWith({
    String? traceId,
    String? normalizedIntent,
    String? intentFingerprint,
    String? primaryPackage,
    Value<int?> appVersionCode = const Value.absent(),
    String? stepsJson,
    int? llmCallsUsed,
    String? status,
    Value<String?> compiledSkillId = const Value.absent(),
    bool? uploadedAnonymously,
    int? createdAt,
  }) => ExecutionTrace(
    traceId: traceId ?? this.traceId,
    normalizedIntent: normalizedIntent ?? this.normalizedIntent,
    intentFingerprint: intentFingerprint ?? this.intentFingerprint,
    primaryPackage: primaryPackage ?? this.primaryPackage,
    appVersionCode: appVersionCode.present
        ? appVersionCode.value
        : this.appVersionCode,
    stepsJson: stepsJson ?? this.stepsJson,
    llmCallsUsed: llmCallsUsed ?? this.llmCallsUsed,
    status: status ?? this.status,
    compiledSkillId: compiledSkillId.present
        ? compiledSkillId.value
        : this.compiledSkillId,
    uploadedAnonymously: uploadedAnonymously ?? this.uploadedAnonymously,
    createdAt: createdAt ?? this.createdAt,
  );
  ExecutionTrace copyWithCompanion(ExecutionTracesCompanion data) {
    return ExecutionTrace(
      traceId: data.traceId.present ? data.traceId.value : this.traceId,
      normalizedIntent: data.normalizedIntent.present
          ? data.normalizedIntent.value
          : this.normalizedIntent,
      intentFingerprint: data.intentFingerprint.present
          ? data.intentFingerprint.value
          : this.intentFingerprint,
      primaryPackage: data.primaryPackage.present
          ? data.primaryPackage.value
          : this.primaryPackage,
      appVersionCode: data.appVersionCode.present
          ? data.appVersionCode.value
          : this.appVersionCode,
      stepsJson: data.stepsJson.present ? data.stepsJson.value : this.stepsJson,
      llmCallsUsed: data.llmCallsUsed.present
          ? data.llmCallsUsed.value
          : this.llmCallsUsed,
      status: data.status.present ? data.status.value : this.status,
      compiledSkillId: data.compiledSkillId.present
          ? data.compiledSkillId.value
          : this.compiledSkillId,
      uploadedAnonymously: data.uploadedAnonymously.present
          ? data.uploadedAnonymously.value
          : this.uploadedAnonymously,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExecutionTrace(')
          ..write('traceId: $traceId, ')
          ..write('normalizedIntent: $normalizedIntent, ')
          ..write('intentFingerprint: $intentFingerprint, ')
          ..write('primaryPackage: $primaryPackage, ')
          ..write('appVersionCode: $appVersionCode, ')
          ..write('stepsJson: $stepsJson, ')
          ..write('llmCallsUsed: $llmCallsUsed, ')
          ..write('status: $status, ')
          ..write('compiledSkillId: $compiledSkillId, ')
          ..write('uploadedAnonymously: $uploadedAnonymously, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    traceId,
    normalizedIntent,
    intentFingerprint,
    primaryPackage,
    appVersionCode,
    stepsJson,
    llmCallsUsed,
    status,
    compiledSkillId,
    uploadedAnonymously,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExecutionTrace &&
          other.traceId == this.traceId &&
          other.normalizedIntent == this.normalizedIntent &&
          other.intentFingerprint == this.intentFingerprint &&
          other.primaryPackage == this.primaryPackage &&
          other.appVersionCode == this.appVersionCode &&
          other.stepsJson == this.stepsJson &&
          other.llmCallsUsed == this.llmCallsUsed &&
          other.status == this.status &&
          other.compiledSkillId == this.compiledSkillId &&
          other.uploadedAnonymously == this.uploadedAnonymously &&
          other.createdAt == this.createdAt);
}

class ExecutionTracesCompanion extends UpdateCompanion<ExecutionTrace> {
  final Value<String> traceId;
  final Value<String> normalizedIntent;
  final Value<String> intentFingerprint;
  final Value<String> primaryPackage;
  final Value<int?> appVersionCode;
  final Value<String> stepsJson;
  final Value<int> llmCallsUsed;
  final Value<String> status;
  final Value<String?> compiledSkillId;
  final Value<bool> uploadedAnonymously;
  final Value<int> createdAt;
  final Value<int> rowid;
  const ExecutionTracesCompanion({
    this.traceId = const Value.absent(),
    this.normalizedIntent = const Value.absent(),
    this.intentFingerprint = const Value.absent(),
    this.primaryPackage = const Value.absent(),
    this.appVersionCode = const Value.absent(),
    this.stepsJson = const Value.absent(),
    this.llmCallsUsed = const Value.absent(),
    this.status = const Value.absent(),
    this.compiledSkillId = const Value.absent(),
    this.uploadedAnonymously = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExecutionTracesCompanion.insert({
    required String traceId,
    required String normalizedIntent,
    required String intentFingerprint,
    required String primaryPackage,
    this.appVersionCode = const Value.absent(),
    required String stepsJson,
    required int llmCallsUsed,
    required String status,
    this.compiledSkillId = const Value.absent(),
    this.uploadedAnonymously = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : traceId = Value(traceId),
       normalizedIntent = Value(normalizedIntent),
       intentFingerprint = Value(intentFingerprint),
       primaryPackage = Value(primaryPackage),
       stepsJson = Value(stepsJson),
       llmCallsUsed = Value(llmCallsUsed),
       status = Value(status),
       createdAt = Value(createdAt);
  static Insertable<ExecutionTrace> custom({
    Expression<String>? traceId,
    Expression<String>? normalizedIntent,
    Expression<String>? intentFingerprint,
    Expression<String>? primaryPackage,
    Expression<int>? appVersionCode,
    Expression<String>? stepsJson,
    Expression<int>? llmCallsUsed,
    Expression<String>? status,
    Expression<String>? compiledSkillId,
    Expression<bool>? uploadedAnonymously,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (traceId != null) 'trace_id': traceId,
      if (normalizedIntent != null) 'normalized_intent': normalizedIntent,
      if (intentFingerprint != null) 'intent_fingerprint': intentFingerprint,
      if (primaryPackage != null) 'primary_package': primaryPackage,
      if (appVersionCode != null) 'app_version_code': appVersionCode,
      if (stepsJson != null) 'steps_json': stepsJson,
      if (llmCallsUsed != null) 'llm_calls_used': llmCallsUsed,
      if (status != null) 'status': status,
      if (compiledSkillId != null) 'compiled_skill_id': compiledSkillId,
      if (uploadedAnonymously != null)
        'uploaded_anonymously': uploadedAnonymously,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExecutionTracesCompanion copyWith({
    Value<String>? traceId,
    Value<String>? normalizedIntent,
    Value<String>? intentFingerprint,
    Value<String>? primaryPackage,
    Value<int?>? appVersionCode,
    Value<String>? stepsJson,
    Value<int>? llmCallsUsed,
    Value<String>? status,
    Value<String?>? compiledSkillId,
    Value<bool>? uploadedAnonymously,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return ExecutionTracesCompanion(
      traceId: traceId ?? this.traceId,
      normalizedIntent: normalizedIntent ?? this.normalizedIntent,
      intentFingerprint: intentFingerprint ?? this.intentFingerprint,
      primaryPackage: primaryPackage ?? this.primaryPackage,
      appVersionCode: appVersionCode ?? this.appVersionCode,
      stepsJson: stepsJson ?? this.stepsJson,
      llmCallsUsed: llmCallsUsed ?? this.llmCallsUsed,
      status: status ?? this.status,
      compiledSkillId: compiledSkillId ?? this.compiledSkillId,
      uploadedAnonymously: uploadedAnonymously ?? this.uploadedAnonymously,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (traceId.present) {
      map['trace_id'] = Variable<String>(traceId.value);
    }
    if (normalizedIntent.present) {
      map['normalized_intent'] = Variable<String>(normalizedIntent.value);
    }
    if (intentFingerprint.present) {
      map['intent_fingerprint'] = Variable<String>(intentFingerprint.value);
    }
    if (primaryPackage.present) {
      map['primary_package'] = Variable<String>(primaryPackage.value);
    }
    if (appVersionCode.present) {
      map['app_version_code'] = Variable<int>(appVersionCode.value);
    }
    if (stepsJson.present) {
      map['steps_json'] = Variable<String>(stepsJson.value);
    }
    if (llmCallsUsed.present) {
      map['llm_calls_used'] = Variable<int>(llmCallsUsed.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (compiledSkillId.present) {
      map['compiled_skill_id'] = Variable<String>(compiledSkillId.value);
    }
    if (uploadedAnonymously.present) {
      map['uploaded_anonymously'] = Variable<bool>(uploadedAnonymously.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExecutionTracesCompanion(')
          ..write('traceId: $traceId, ')
          ..write('normalizedIntent: $normalizedIntent, ')
          ..write('intentFingerprint: $intentFingerprint, ')
          ..write('primaryPackage: $primaryPackage, ')
          ..write('appVersionCode: $appVersionCode, ')
          ..write('stepsJson: $stepsJson, ')
          ..write('llmCallsUsed: $llmCallsUsed, ')
          ..write('status: $status, ')
          ..write('compiledSkillId: $compiledSkillId, ')
          ..write('uploadedAnonymously: $uploadedAnonymously, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SkillDedupCacheTable extends SkillDedupCache
    with TableInfo<$SkillDedupCacheTable, SkillDedupCacheData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SkillDedupCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _skillIdMeta = const VerificationMeta(
    'skillId',
  );
  @override
  late final GeneratedColumn<String> skillId = GeneratedColumn<String>(
    'skill_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemKeyMeta = const VerificationMeta(
    'itemKey',
  );
  @override
  late final GeneratedColumn<String> itemKey = GeneratedColumn<String>(
    'item_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [skillId, itemKey, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'skill_dedup_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<SkillDedupCacheData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('skill_id')) {
      context.handle(
        _skillIdMeta,
        skillId.isAcceptableOrUnknown(data['skill_id']!, _skillIdMeta),
      );
    } else if (isInserting) {
      context.missing(_skillIdMeta);
    }
    if (data.containsKey('item_key')) {
      context.handle(
        _itemKeyMeta,
        itemKey.isAcceptableOrUnknown(data['item_key']!, _itemKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_itemKeyMeta);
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
  Set<GeneratedColumn> get $primaryKey => {skillId, itemKey};
  @override
  SkillDedupCacheData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SkillDedupCacheData(
      skillId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}skill_id'],
      )!,
      itemKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_key'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SkillDedupCacheTable createAlias(String alias) {
    return $SkillDedupCacheTable(attachedDatabase, alias);
  }
}

class SkillDedupCacheData extends DataClass
    implements Insertable<SkillDedupCacheData> {
  final String skillId;
  final String itemKey;
  final int createdAt;
  const SkillDedupCacheData({
    required this.skillId,
    required this.itemKey,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['skill_id'] = Variable<String>(skillId);
    map['item_key'] = Variable<String>(itemKey);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  SkillDedupCacheCompanion toCompanion(bool nullToAbsent) {
    return SkillDedupCacheCompanion(
      skillId: Value(skillId),
      itemKey: Value(itemKey),
      createdAt: Value(createdAt),
    );
  }

  factory SkillDedupCacheData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SkillDedupCacheData(
      skillId: serializer.fromJson<String>(json['skillId']),
      itemKey: serializer.fromJson<String>(json['itemKey']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'skillId': serializer.toJson<String>(skillId),
      'itemKey': serializer.toJson<String>(itemKey),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  SkillDedupCacheData copyWith({
    String? skillId,
    String? itemKey,
    int? createdAt,
  }) => SkillDedupCacheData(
    skillId: skillId ?? this.skillId,
    itemKey: itemKey ?? this.itemKey,
    createdAt: createdAt ?? this.createdAt,
  );
  SkillDedupCacheData copyWithCompanion(SkillDedupCacheCompanion data) {
    return SkillDedupCacheData(
      skillId: data.skillId.present ? data.skillId.value : this.skillId,
      itemKey: data.itemKey.present ? data.itemKey.value : this.itemKey,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SkillDedupCacheData(')
          ..write('skillId: $skillId, ')
          ..write('itemKey: $itemKey, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(skillId, itemKey, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SkillDedupCacheData &&
          other.skillId == this.skillId &&
          other.itemKey == this.itemKey &&
          other.createdAt == this.createdAt);
}

class SkillDedupCacheCompanion extends UpdateCompanion<SkillDedupCacheData> {
  final Value<String> skillId;
  final Value<String> itemKey;
  final Value<int> createdAt;
  final Value<int> rowid;
  const SkillDedupCacheCompanion({
    this.skillId = const Value.absent(),
    this.itemKey = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SkillDedupCacheCompanion.insert({
    required String skillId,
    required String itemKey,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : skillId = Value(skillId),
       itemKey = Value(itemKey),
       createdAt = Value(createdAt);
  static Insertable<SkillDedupCacheData> custom({
    Expression<String>? skillId,
    Expression<String>? itemKey,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (skillId != null) 'skill_id': skillId,
      if (itemKey != null) 'item_key': itemKey,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SkillDedupCacheCompanion copyWith({
    Value<String>? skillId,
    Value<String>? itemKey,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return SkillDedupCacheCompanion(
      skillId: skillId ?? this.skillId,
      itemKey: itemKey ?? this.itemKey,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (skillId.present) {
      map['skill_id'] = Variable<String>(skillId.value);
    }
    if (itemKey.present) {
      map['item_key'] = Variable<String>(itemKey.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SkillDedupCacheCompanion(')
          ..write('skillId: $skillId, ')
          ..write('itemKey: $itemKey, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CommunityPackSyncTable extends CommunityPackSync
    with TableInfo<$CommunityPackSyncTable, CommunityPackSyncData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CommunityPackSyncTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _packageNameMeta = const VerificationMeta(
    'packageName',
  );
  @override
  late final GeneratedColumn<String> packageName = GeneratedColumn<String>(
    'package_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appVersionCodeMeta = const VerificationMeta(
    'appVersionCode',
  );
  @override
  late final GeneratedColumn<int> appVersionCode = GeneratedColumn<int>(
    'app_version_code',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _etagMeta = const VerificationMeta('etag');
  @override
  late final GeneratedColumn<String> etag = GeneratedColumn<String>(
    'etag',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _signatureVerifiedMeta = const VerificationMeta(
    'signatureVerified',
  );
  @override
  late final GeneratedColumn<bool> signatureVerified = GeneratedColumn<bool>(
    'signature_verified',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("signature_verified" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<int> syncedAt = GeneratedColumn<int>(
    'synced_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    packageName,
    appVersionCode,
    etag,
    signatureVerified,
    syncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'community_pack_sync';
  @override
  VerificationContext validateIntegrity(
    Insertable<CommunityPackSyncData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('package_name')) {
      context.handle(
        _packageNameMeta,
        packageName.isAcceptableOrUnknown(
          data['package_name']!,
          _packageNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_packageNameMeta);
    }
    if (data.containsKey('app_version_code')) {
      context.handle(
        _appVersionCodeMeta,
        appVersionCode.isAcceptableOrUnknown(
          data['app_version_code']!,
          _appVersionCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_appVersionCodeMeta);
    }
    if (data.containsKey('etag')) {
      context.handle(
        _etagMeta,
        etag.isAcceptableOrUnknown(data['etag']!, _etagMeta),
      );
    } else if (isInserting) {
      context.missing(_etagMeta);
    }
    if (data.containsKey('signature_verified')) {
      context.handle(
        _signatureVerifiedMeta,
        signatureVerified.isAcceptableOrUnknown(
          data['signature_verified']!,
          _signatureVerifiedMeta,
        ),
      );
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_syncedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {packageName};
  @override
  CommunityPackSyncData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CommunityPackSyncData(
      packageName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_name'],
      )!,
      appVersionCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}app_version_code'],
      )!,
      etag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}etag'],
      )!,
      signatureVerified: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}signature_verified'],
      )!,
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}synced_at'],
      )!,
    );
  }

  @override
  $CommunityPackSyncTable createAlias(String alias) {
    return $CommunityPackSyncTable(attachedDatabase, alias);
  }
}

class CommunityPackSyncData extends DataClass
    implements Insertable<CommunityPackSyncData> {
  final String packageName;
  final int appVersionCode;
  final String etag;
  final bool signatureVerified;
  final int syncedAt;
  const CommunityPackSyncData({
    required this.packageName,
    required this.appVersionCode,
    required this.etag,
    required this.signatureVerified,
    required this.syncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['package_name'] = Variable<String>(packageName);
    map['app_version_code'] = Variable<int>(appVersionCode);
    map['etag'] = Variable<String>(etag);
    map['signature_verified'] = Variable<bool>(signatureVerified);
    map['synced_at'] = Variable<int>(syncedAt);
    return map;
  }

  CommunityPackSyncCompanion toCompanion(bool nullToAbsent) {
    return CommunityPackSyncCompanion(
      packageName: Value(packageName),
      appVersionCode: Value(appVersionCode),
      etag: Value(etag),
      signatureVerified: Value(signatureVerified),
      syncedAt: Value(syncedAt),
    );
  }

  factory CommunityPackSyncData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CommunityPackSyncData(
      packageName: serializer.fromJson<String>(json['packageName']),
      appVersionCode: serializer.fromJson<int>(json['appVersionCode']),
      etag: serializer.fromJson<String>(json['etag']),
      signatureVerified: serializer.fromJson<bool>(json['signatureVerified']),
      syncedAt: serializer.fromJson<int>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'packageName': serializer.toJson<String>(packageName),
      'appVersionCode': serializer.toJson<int>(appVersionCode),
      'etag': serializer.toJson<String>(etag),
      'signatureVerified': serializer.toJson<bool>(signatureVerified),
      'syncedAt': serializer.toJson<int>(syncedAt),
    };
  }

  CommunityPackSyncData copyWith({
    String? packageName,
    int? appVersionCode,
    String? etag,
    bool? signatureVerified,
    int? syncedAt,
  }) => CommunityPackSyncData(
    packageName: packageName ?? this.packageName,
    appVersionCode: appVersionCode ?? this.appVersionCode,
    etag: etag ?? this.etag,
    signatureVerified: signatureVerified ?? this.signatureVerified,
    syncedAt: syncedAt ?? this.syncedAt,
  );
  CommunityPackSyncData copyWithCompanion(CommunityPackSyncCompanion data) {
    return CommunityPackSyncData(
      packageName: data.packageName.present
          ? data.packageName.value
          : this.packageName,
      appVersionCode: data.appVersionCode.present
          ? data.appVersionCode.value
          : this.appVersionCode,
      etag: data.etag.present ? data.etag.value : this.etag,
      signatureVerified: data.signatureVerified.present
          ? data.signatureVerified.value
          : this.signatureVerified,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CommunityPackSyncData(')
          ..write('packageName: $packageName, ')
          ..write('appVersionCode: $appVersionCode, ')
          ..write('etag: $etag, ')
          ..write('signatureVerified: $signatureVerified, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    packageName,
    appVersionCode,
    etag,
    signatureVerified,
    syncedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CommunityPackSyncData &&
          other.packageName == this.packageName &&
          other.appVersionCode == this.appVersionCode &&
          other.etag == this.etag &&
          other.signatureVerified == this.signatureVerified &&
          other.syncedAt == this.syncedAt);
}

class CommunityPackSyncCompanion
    extends UpdateCompanion<CommunityPackSyncData> {
  final Value<String> packageName;
  final Value<int> appVersionCode;
  final Value<String> etag;
  final Value<bool> signatureVerified;
  final Value<int> syncedAt;
  final Value<int> rowid;
  const CommunityPackSyncCompanion({
    this.packageName = const Value.absent(),
    this.appVersionCode = const Value.absent(),
    this.etag = const Value.absent(),
    this.signatureVerified = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CommunityPackSyncCompanion.insert({
    required String packageName,
    required int appVersionCode,
    required String etag,
    this.signatureVerified = const Value.absent(),
    required int syncedAt,
    this.rowid = const Value.absent(),
  }) : packageName = Value(packageName),
       appVersionCode = Value(appVersionCode),
       etag = Value(etag),
       syncedAt = Value(syncedAt);
  static Insertable<CommunityPackSyncData> custom({
    Expression<String>? packageName,
    Expression<int>? appVersionCode,
    Expression<String>? etag,
    Expression<bool>? signatureVerified,
    Expression<int>? syncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (packageName != null) 'package_name': packageName,
      if (appVersionCode != null) 'app_version_code': appVersionCode,
      if (etag != null) 'etag': etag,
      if (signatureVerified != null) 'signature_verified': signatureVerified,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CommunityPackSyncCompanion copyWith({
    Value<String>? packageName,
    Value<int>? appVersionCode,
    Value<String>? etag,
    Value<bool>? signatureVerified,
    Value<int>? syncedAt,
    Value<int>? rowid,
  }) {
    return CommunityPackSyncCompanion(
      packageName: packageName ?? this.packageName,
      appVersionCode: appVersionCode ?? this.appVersionCode,
      etag: etag ?? this.etag,
      signatureVerified: signatureVerified ?? this.signatureVerified,
      syncedAt: syncedAt ?? this.syncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (packageName.present) {
      map['package_name'] = Variable<String>(packageName.value);
    }
    if (appVersionCode.present) {
      map['app_version_code'] = Variable<int>(appVersionCode.value);
    }
    if (etag.present) {
      map['etag'] = Variable<String>(etag.value);
    }
    if (signatureVerified.present) {
      map['signature_verified'] = Variable<bool>(signatureVerified.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<int>(syncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CommunityPackSyncCompanion(')
          ..write('packageName: $packageName, ')
          ..write('appVersionCode: $appVersionCode, ')
          ..write('etag: $etag, ')
          ..write('signatureVerified: $signatureVerified, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ConversationsTable conversations = $ConversationsTable(this);
  late final $MessagesTable messages = $MessagesTable(this);
  late final $PersonasTable personas = $PersonasTable(this);
  late final $McpServersTable mcpServers = $McpServersTable(this);
  late final $ProviderConfigsTable providerConfigs = $ProviderConfigsTable(
    this,
  );
  late final $AgentRunsTable agentRuns = $AgentRunsTable(this);
  late final $CompiledSkillsTable compiledSkills = $CompiledSkillsTable(this);
  late final $ExecutionTracesTable executionTraces = $ExecutionTracesTable(
    this,
  );
  late final $SkillDedupCacheTable skillDedupCache = $SkillDedupCacheTable(
    this,
  );
  late final $CommunityPackSyncTable communityPackSync =
      $CommunityPackSyncTable(this);
  late final ConversationsDao conversationsDao = ConversationsDao(
    this as AppDatabase,
  );
  late final MessagesDao messagesDao = MessagesDao(this as AppDatabase);
  late final PersonasDao personasDao = PersonasDao(this as AppDatabase);
  late final McpServersDao mcpServersDao = McpServersDao(this as AppDatabase);
  late final ProviderConfigsDao providerConfigsDao = ProviderConfigsDao(
    this as AppDatabase,
  );
  late final AgentRunsDao agentRunsDao = AgentRunsDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    conversations,
    messages,
    personas,
    mcpServers,
    providerConfigs,
    agentRuns,
    compiledSkills,
    executionTraces,
    skillDedupCache,
    communityPackSync,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'conversations',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('messages', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ConversationsTableCreateCompanionBuilder =
    ConversationsCompanion Function({
      required String id,
      Value<String> title,
      Value<String?> personaId,
      Value<String?> providerId,
      Value<String?> model,
      Value<bool> pinned,
      Value<String?> branchedFromId,
      Value<String> source,
      Value<String> mcpServerIds,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ConversationsTableUpdateCompanionBuilder =
    ConversationsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String?> personaId,
      Value<String?> providerId,
      Value<String?> model,
      Value<bool> pinned,
      Value<String?> branchedFromId,
      Value<String> source,
      Value<String> mcpServerIds,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$ConversationsTableReferences
    extends BaseReferences<_$AppDatabase, $ConversationsTable, Conversation> {
  $$ConversationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$MessagesTable, List<Message>> _messagesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.messages,
    aliasName: 'conversations__id__messages__conversation_id',
  );

  $$MessagesTableProcessedTableManager get messagesRefs {
    final manager = $$MessagesTableTableManager(
      $_db,
      $_db.messages,
    ).filter((f) => f.conversationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_messagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ConversationsTableFilterComposer
    extends Composer<_$AppDatabase, $ConversationsTable> {
  $$ConversationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personaId => $composableBuilder(
    column: $table.personaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get providerId => $composableBuilder(
    column: $table.providerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pinned => $composableBuilder(
    column: $table.pinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get branchedFromId => $composableBuilder(
    column: $table.branchedFromId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mcpServerIds => $composableBuilder(
    column: $table.mcpServerIds,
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

  Expression<bool> messagesRefs(
    Expression<bool> Function($$MessagesTableFilterComposer f) f,
  ) {
    final $$MessagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.conversationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableFilterComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ConversationsTableOrderingComposer
    extends Composer<_$AppDatabase, $ConversationsTable> {
  $$ConversationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personaId => $composableBuilder(
    column: $table.personaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get providerId => $composableBuilder(
    column: $table.providerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pinned => $composableBuilder(
    column: $table.pinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get branchedFromId => $composableBuilder(
    column: $table.branchedFromId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mcpServerIds => $composableBuilder(
    column: $table.mcpServerIds,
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
}

class $$ConversationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConversationsTable> {
  $$ConversationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get personaId =>
      $composableBuilder(column: $table.personaId, builder: (column) => column);

  GeneratedColumn<String> get providerId => $composableBuilder(
    column: $table.providerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<bool> get pinned =>
      $composableBuilder(column: $table.pinned, builder: (column) => column);

  GeneratedColumn<String> get branchedFromId => $composableBuilder(
    column: $table.branchedFromId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get mcpServerIds => $composableBuilder(
    column: $table.mcpServerIds,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> messagesRefs<T extends Object>(
    Expression<T> Function($$MessagesTableAnnotationComposer a) f,
  ) {
    final $$MessagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.messages,
      getReferencedColumn: (t) => t.conversationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MessagesTableAnnotationComposer(
            $db: $db,
            $table: $db.messages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ConversationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConversationsTable,
          Conversation,
          $$ConversationsTableFilterComposer,
          $$ConversationsTableOrderingComposer,
          $$ConversationsTableAnnotationComposer,
          $$ConversationsTableCreateCompanionBuilder,
          $$ConversationsTableUpdateCompanionBuilder,
          (Conversation, $$ConversationsTableReferences),
          Conversation,
          PrefetchHooks Function({bool messagesRefs})
        > {
  $$ConversationsTableTableManager(_$AppDatabase db, $ConversationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConversationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConversationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConversationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> personaId = const Value.absent(),
                Value<String?> providerId = const Value.absent(),
                Value<String?> model = const Value.absent(),
                Value<bool> pinned = const Value.absent(),
                Value<String?> branchedFromId = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> mcpServerIds = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConversationsCompanion(
                id: id,
                title: title,
                personaId: personaId,
                providerId: providerId,
                model: model,
                pinned: pinned,
                branchedFromId: branchedFromId,
                source: source,
                mcpServerIds: mcpServerIds,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String> title = const Value.absent(),
                Value<String?> personaId = const Value.absent(),
                Value<String?> providerId = const Value.absent(),
                Value<String?> model = const Value.absent(),
                Value<bool> pinned = const Value.absent(),
                Value<String?> branchedFromId = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> mcpServerIds = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ConversationsCompanion.insert(
                id: id,
                title: title,
                personaId: personaId,
                providerId: providerId,
                model: model,
                pinned: pinned,
                branchedFromId: branchedFromId,
                source: source,
                mcpServerIds: mcpServerIds,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ConversationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({messagesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (messagesRefs) db.messages],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (messagesRefs)
                    await $_getPrefetchedData<
                      Conversation,
                      $ConversationsTable,
                      Message
                    >(
                      currentTable: table,
                      referencedTable: $$ConversationsTableReferences
                          ._messagesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ConversationsTableReferences(
                            db,
                            table,
                            p0,
                          ).messagesRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where(
                            (e) => e.conversationId == item.id,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ConversationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConversationsTable,
      Conversation,
      $$ConversationsTableFilterComposer,
      $$ConversationsTableOrderingComposer,
      $$ConversationsTableAnnotationComposer,
      $$ConversationsTableCreateCompanionBuilder,
      $$ConversationsTableUpdateCompanionBuilder,
      (Conversation, $$ConversationsTableReferences),
      Conversation,
      PrefetchHooks Function({bool messagesRefs})
    >;
typedef $$MessagesTableCreateCompanionBuilder =
    MessagesCompanion Function({
      required String id,
      required String conversationId,
      required String role,
      Value<String> content,
      Value<String?> toolCallsJson,
      Value<String?> toolCallId,
      Value<String?> toolName,
      Value<String?> attachmentsJson,
      Value<int?> promptTokens,
      Value<int?> completionTokens,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$MessagesTableUpdateCompanionBuilder =
    MessagesCompanion Function({
      Value<String> id,
      Value<String> conversationId,
      Value<String> role,
      Value<String> content,
      Value<String?> toolCallsJson,
      Value<String?> toolCallId,
      Value<String?> toolName,
      Value<String?> attachmentsJson,
      Value<int?> promptTokens,
      Value<int?> completionTokens,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$MessagesTableReferences
    extends BaseReferences<_$AppDatabase, $MessagesTable, Message> {
  $$MessagesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ConversationsTable _conversationIdTable(_$AppDatabase db) => db
      .conversations
      .createAlias('messages__conversation_id__conversations__id');

  $$ConversationsTableProcessedTableManager get conversationId {
    final $_column = $_itemColumn<String>('conversation_id')!;

    final manager = $$ConversationsTableTableManager(
      $_db,
      $_db.conversations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_conversationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MessagesTableFilterComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toolCallsJson => $composableBuilder(
    column: $table.toolCallsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toolCallId => $composableBuilder(
    column: $table.toolCallId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toolName => $composableBuilder(
    column: $table.toolName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attachmentsJson => $composableBuilder(
    column: $table.attachmentsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get promptTokens => $composableBuilder(
    column: $table.promptTokens,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completionTokens => $composableBuilder(
    column: $table.completionTokens,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ConversationsTableFilterComposer get conversationId {
    final $$ConversationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conversationId,
      referencedTable: $db.conversations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConversationsTableFilterComposer(
            $db: $db,
            $table: $db.conversations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MessagesTableOrderingComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toolCallsJson => $composableBuilder(
    column: $table.toolCallsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toolCallId => $composableBuilder(
    column: $table.toolCallId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toolName => $composableBuilder(
    column: $table.toolName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attachmentsJson => $composableBuilder(
    column: $table.attachmentsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get promptTokens => $composableBuilder(
    column: $table.promptTokens,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completionTokens => $composableBuilder(
    column: $table.completionTokens,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ConversationsTableOrderingComposer get conversationId {
    final $$ConversationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conversationId,
      referencedTable: $db.conversations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConversationsTableOrderingComposer(
            $db: $db,
            $table: $db.conversations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MessagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MessagesTable> {
  $$MessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get toolCallsJson => $composableBuilder(
    column: $table.toolCallsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get toolCallId => $composableBuilder(
    column: $table.toolCallId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get toolName =>
      $composableBuilder(column: $table.toolName, builder: (column) => column);

  GeneratedColumn<String> get attachmentsJson => $composableBuilder(
    column: $table.attachmentsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get promptTokens => $composableBuilder(
    column: $table.promptTokens,
    builder: (column) => column,
  );

  GeneratedColumn<int> get completionTokens => $composableBuilder(
    column: $table.completionTokens,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ConversationsTableAnnotationComposer get conversationId {
    final $$ConversationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conversationId,
      referencedTable: $db.conversations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConversationsTableAnnotationComposer(
            $db: $db,
            $table: $db.conversations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MessagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MessagesTable,
          Message,
          $$MessagesTableFilterComposer,
          $$MessagesTableOrderingComposer,
          $$MessagesTableAnnotationComposer,
          $$MessagesTableCreateCompanionBuilder,
          $$MessagesTableUpdateCompanionBuilder,
          (Message, $$MessagesTableReferences),
          Message,
          PrefetchHooks Function({bool conversationId})
        > {
  $$MessagesTableTableManager(_$AppDatabase db, $MessagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> conversationId = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String?> toolCallsJson = const Value.absent(),
                Value<String?> toolCallId = const Value.absent(),
                Value<String?> toolName = const Value.absent(),
                Value<String?> attachmentsJson = const Value.absent(),
                Value<int?> promptTokens = const Value.absent(),
                Value<int?> completionTokens = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MessagesCompanion(
                id: id,
                conversationId: conversationId,
                role: role,
                content: content,
                toolCallsJson: toolCallsJson,
                toolCallId: toolCallId,
                toolName: toolName,
                attachmentsJson: attachmentsJson,
                promptTokens: promptTokens,
                completionTokens: completionTokens,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String conversationId,
                required String role,
                Value<String> content = const Value.absent(),
                Value<String?> toolCallsJson = const Value.absent(),
                Value<String?> toolCallId = const Value.absent(),
                Value<String?> toolName = const Value.absent(),
                Value<String?> attachmentsJson = const Value.absent(),
                Value<int?> promptTokens = const Value.absent(),
                Value<int?> completionTokens = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => MessagesCompanion.insert(
                id: id,
                conversationId: conversationId,
                role: role,
                content: content,
                toolCallsJson: toolCallsJson,
                toolCallId: toolCallId,
                toolName: toolName,
                attachmentsJson: attachmentsJson,
                promptTokens: promptTokens,
                completionTokens: completionTokens,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$MessagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({conversationId = false}) {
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
                    if (conversationId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.conversationId,
                                referencedTable: $$MessagesTableReferences
                                    ._conversationIdTable(db),
                                referencedColumn: $$MessagesTableReferences
                                    ._conversationIdTable(db)
                                    .id,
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

typedef $$MessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MessagesTable,
      Message,
      $$MessagesTableFilterComposer,
      $$MessagesTableOrderingComposer,
      $$MessagesTableAnnotationComposer,
      $$MessagesTableCreateCompanionBuilder,
      $$MessagesTableUpdateCompanionBuilder,
      (Message, $$MessagesTableReferences),
      Message,
      PrefetchHooks Function({bool conversationId})
    >;
typedef $$PersonasTableCreateCompanionBuilder =
    PersonasCompanion Function({
      required String id,
      required String name,
      Value<String> systemPrompt,
      Value<String> icon,
      Value<bool> isBuiltIn,
      Value<int> rowid,
    });
typedef $$PersonasTableUpdateCompanionBuilder =
    PersonasCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> systemPrompt,
      Value<String> icon,
      Value<bool> isBuiltIn,
      Value<int> rowid,
    });

class $$PersonasTableFilterComposer
    extends Composer<_$AppDatabase, $PersonasTable> {
  $$PersonasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get systemPrompt => $composableBuilder(
    column: $table.systemPrompt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBuiltIn => $composableBuilder(
    column: $table.isBuiltIn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PersonasTableOrderingComposer
    extends Composer<_$AppDatabase, $PersonasTable> {
  $$PersonasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get systemPrompt => $composableBuilder(
    column: $table.systemPrompt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBuiltIn => $composableBuilder(
    column: $table.isBuiltIn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PersonasTableAnnotationComposer
    extends Composer<_$AppDatabase, $PersonasTable> {
  $$PersonasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get systemPrompt => $composableBuilder(
    column: $table.systemPrompt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<bool> get isBuiltIn =>
      $composableBuilder(column: $table.isBuiltIn, builder: (column) => column);
}

class $$PersonasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PersonasTable,
          Persona,
          $$PersonasTableFilterComposer,
          $$PersonasTableOrderingComposer,
          $$PersonasTableAnnotationComposer,
          $$PersonasTableCreateCompanionBuilder,
          $$PersonasTableUpdateCompanionBuilder,
          (Persona, BaseReferences<_$AppDatabase, $PersonasTable, Persona>),
          Persona,
          PrefetchHooks Function()
        > {
  $$PersonasTableTableManager(_$AppDatabase db, $PersonasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PersonasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PersonasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PersonasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> systemPrompt = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<bool> isBuiltIn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PersonasCompanion(
                id: id,
                name: name,
                systemPrompt: systemPrompt,
                icon: icon,
                isBuiltIn: isBuiltIn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> systemPrompt = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<bool> isBuiltIn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PersonasCompanion.insert(
                id: id,
                name: name,
                systemPrompt: systemPrompt,
                icon: icon,
                isBuiltIn: isBuiltIn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PersonasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PersonasTable,
      Persona,
      $$PersonasTableFilterComposer,
      $$PersonasTableOrderingComposer,
      $$PersonasTableAnnotationComposer,
      $$PersonasTableCreateCompanionBuilder,
      $$PersonasTableUpdateCompanionBuilder,
      (Persona, BaseReferences<_$AppDatabase, $PersonasTable, Persona>),
      Persona,
      PrefetchHooks Function()
    >;
typedef $$McpServersTableCreateCompanionBuilder =
    McpServersCompanion Function({
      required String id,
      required String name,
      Value<String> transport,
      required String url,
      Value<bool> enabled,
      Value<String> lastStatus,
      Value<String> toolConfirmations,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$McpServersTableUpdateCompanionBuilder =
    McpServersCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> transport,
      Value<String> url,
      Value<bool> enabled,
      Value<String> lastStatus,
      Value<String> toolConfirmations,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$McpServersTableFilterComposer
    extends Composer<_$AppDatabase, $McpServersTable> {
  $$McpServersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transport => $composableBuilder(
    column: $table.transport,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastStatus => $composableBuilder(
    column: $table.lastStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toolConfirmations => $composableBuilder(
    column: $table.toolConfirmations,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$McpServersTableOrderingComposer
    extends Composer<_$AppDatabase, $McpServersTable> {
  $$McpServersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transport => $composableBuilder(
    column: $table.transport,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastStatus => $composableBuilder(
    column: $table.lastStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toolConfirmations => $composableBuilder(
    column: $table.toolConfirmations,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$McpServersTableAnnotationComposer
    extends Composer<_$AppDatabase, $McpServersTable> {
  $$McpServersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get transport =>
      $composableBuilder(column: $table.transport, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<String> get lastStatus => $composableBuilder(
    column: $table.lastStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get toolConfirmations => $composableBuilder(
    column: $table.toolConfirmations,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$McpServersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $McpServersTable,
          McpServer,
          $$McpServersTableFilterComposer,
          $$McpServersTableOrderingComposer,
          $$McpServersTableAnnotationComposer,
          $$McpServersTableCreateCompanionBuilder,
          $$McpServersTableUpdateCompanionBuilder,
          (
            McpServer,
            BaseReferences<_$AppDatabase, $McpServersTable, McpServer>,
          ),
          McpServer,
          PrefetchHooks Function()
        > {
  $$McpServersTableTableManager(_$AppDatabase db, $McpServersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$McpServersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$McpServersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$McpServersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> transport = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<String> lastStatus = const Value.absent(),
                Value<String> toolConfirmations = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => McpServersCompanion(
                id: id,
                name: name,
                transport: transport,
                url: url,
                enabled: enabled,
                lastStatus: lastStatus,
                toolConfirmations: toolConfirmations,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> transport = const Value.absent(),
                required String url,
                Value<bool> enabled = const Value.absent(),
                Value<String> lastStatus = const Value.absent(),
                Value<String> toolConfirmations = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => McpServersCompanion.insert(
                id: id,
                name: name,
                transport: transport,
                url: url,
                enabled: enabled,
                lastStatus: lastStatus,
                toolConfirmations: toolConfirmations,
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

typedef $$McpServersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $McpServersTable,
      McpServer,
      $$McpServersTableFilterComposer,
      $$McpServersTableOrderingComposer,
      $$McpServersTableAnnotationComposer,
      $$McpServersTableCreateCompanionBuilder,
      $$McpServersTableUpdateCompanionBuilder,
      (McpServer, BaseReferences<_$AppDatabase, $McpServersTable, McpServer>),
      McpServer,
      PrefetchHooks Function()
    >;
typedef $$ProviderConfigsTableCreateCompanionBuilder =
    ProviderConfigsCompanion Function({
      required String id,
      required String type,
      required String name,
      Value<String> baseUrl,
      Value<String> defaultModel,
      Value<String> paramsJson,
      Value<bool> isDefault,
      Value<bool> hasKey,
      Value<int> priorityOrder,
      Value<bool> supportsVision,
      Value<bool> supportsJsonSchema,
      Value<int> maxContextTokens,
      Value<int> cooldownUntilEpoch,
      Value<bool> isEnabled,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$ProviderConfigsTableUpdateCompanionBuilder =
    ProviderConfigsCompanion Function({
      Value<String> id,
      Value<String> type,
      Value<String> name,
      Value<String> baseUrl,
      Value<String> defaultModel,
      Value<String> paramsJson,
      Value<bool> isDefault,
      Value<bool> hasKey,
      Value<int> priorityOrder,
      Value<bool> supportsVision,
      Value<bool> supportsJsonSchema,
      Value<int> maxContextTokens,
      Value<int> cooldownUntilEpoch,
      Value<bool> isEnabled,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$ProviderConfigsTableFilterComposer
    extends Composer<_$AppDatabase, $ProviderConfigsTable> {
  $$ProviderConfigsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baseUrl => $composableBuilder(
    column: $table.baseUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultModel => $composableBuilder(
    column: $table.defaultModel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paramsJson => $composableBuilder(
    column: $table.paramsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasKey => $composableBuilder(
    column: $table.hasKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priorityOrder => $composableBuilder(
    column: $table.priorityOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get supportsVision => $composableBuilder(
    column: $table.supportsVision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get supportsJsonSchema => $composableBuilder(
    column: $table.supportsJsonSchema,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxContextTokens => $composableBuilder(
    column: $table.maxContextTokens,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cooldownUntilEpoch => $composableBuilder(
    column: $table.cooldownUntilEpoch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProviderConfigsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProviderConfigsTable> {
  $$ProviderConfigsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseUrl => $composableBuilder(
    column: $table.baseUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultModel => $composableBuilder(
    column: $table.defaultModel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paramsJson => $composableBuilder(
    column: $table.paramsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasKey => $composableBuilder(
    column: $table.hasKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priorityOrder => $composableBuilder(
    column: $table.priorityOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get supportsVision => $composableBuilder(
    column: $table.supportsVision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get supportsJsonSchema => $composableBuilder(
    column: $table.supportsJsonSchema,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxContextTokens => $composableBuilder(
    column: $table.maxContextTokens,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cooldownUntilEpoch => $composableBuilder(
    column: $table.cooldownUntilEpoch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProviderConfigsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProviderConfigsTable> {
  $$ProviderConfigsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get baseUrl =>
      $composableBuilder(column: $table.baseUrl, builder: (column) => column);

  GeneratedColumn<String> get defaultModel => $composableBuilder(
    column: $table.defaultModel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paramsJson => $composableBuilder(
    column: $table.paramsJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<bool> get hasKey =>
      $composableBuilder(column: $table.hasKey, builder: (column) => column);

  GeneratedColumn<int> get priorityOrder => $composableBuilder(
    column: $table.priorityOrder,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get supportsVision => $composableBuilder(
    column: $table.supportsVision,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get supportsJsonSchema => $composableBuilder(
    column: $table.supportsJsonSchema,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxContextTokens => $composableBuilder(
    column: $table.maxContextTokens,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cooldownUntilEpoch => $composableBuilder(
    column: $table.cooldownUntilEpoch,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ProviderConfigsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProviderConfigsTable,
          ProviderConfig,
          $$ProviderConfigsTableFilterComposer,
          $$ProviderConfigsTableOrderingComposer,
          $$ProviderConfigsTableAnnotationComposer,
          $$ProviderConfigsTableCreateCompanionBuilder,
          $$ProviderConfigsTableUpdateCompanionBuilder,
          (
            ProviderConfig,
            BaseReferences<
              _$AppDatabase,
              $ProviderConfigsTable,
              ProviderConfig
            >,
          ),
          ProviderConfig,
          PrefetchHooks Function()
        > {
  $$ProviderConfigsTableTableManager(
    _$AppDatabase db,
    $ProviderConfigsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProviderConfigsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProviderConfigsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProviderConfigsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> baseUrl = const Value.absent(),
                Value<String> defaultModel = const Value.absent(),
                Value<String> paramsJson = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<bool> hasKey = const Value.absent(),
                Value<int> priorityOrder = const Value.absent(),
                Value<bool> supportsVision = const Value.absent(),
                Value<bool> supportsJsonSchema = const Value.absent(),
                Value<int> maxContextTokens = const Value.absent(),
                Value<int> cooldownUntilEpoch = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProviderConfigsCompanion(
                id: id,
                type: type,
                name: name,
                baseUrl: baseUrl,
                defaultModel: defaultModel,
                paramsJson: paramsJson,
                isDefault: isDefault,
                hasKey: hasKey,
                priorityOrder: priorityOrder,
                supportsVision: supportsVision,
                supportsJsonSchema: supportsJsonSchema,
                maxContextTokens: maxContextTokens,
                cooldownUntilEpoch: cooldownUntilEpoch,
                isEnabled: isEnabled,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String type,
                required String name,
                Value<String> baseUrl = const Value.absent(),
                Value<String> defaultModel = const Value.absent(),
                Value<String> paramsJson = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<bool> hasKey = const Value.absent(),
                Value<int> priorityOrder = const Value.absent(),
                Value<bool> supportsVision = const Value.absent(),
                Value<bool> supportsJsonSchema = const Value.absent(),
                Value<int> maxContextTokens = const Value.absent(),
                Value<int> cooldownUntilEpoch = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ProviderConfigsCompanion.insert(
                id: id,
                type: type,
                name: name,
                baseUrl: baseUrl,
                defaultModel: defaultModel,
                paramsJson: paramsJson,
                isDefault: isDefault,
                hasKey: hasKey,
                priorityOrder: priorityOrder,
                supportsVision: supportsVision,
                supportsJsonSchema: supportsJsonSchema,
                maxContextTokens: maxContextTokens,
                cooldownUntilEpoch: cooldownUntilEpoch,
                isEnabled: isEnabled,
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

typedef $$ProviderConfigsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProviderConfigsTable,
      ProviderConfig,
      $$ProviderConfigsTableFilterComposer,
      $$ProviderConfigsTableOrderingComposer,
      $$ProviderConfigsTableAnnotationComposer,
      $$ProviderConfigsTableCreateCompanionBuilder,
      $$ProviderConfigsTableUpdateCompanionBuilder,
      (
        ProviderConfig,
        BaseReferences<_$AppDatabase, $ProviderConfigsTable, ProviderConfig>,
      ),
      ProviderConfig,
      PrefetchHooks Function()
    >;
typedef $$AgentRunsTableCreateCompanionBuilder =
    AgentRunsCompanion Function({
      required String id,
      required String conversationId,
      Value<String?> triggerMessageId,
      Value<String> status,
      Value<String> stepsJson,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$AgentRunsTableUpdateCompanionBuilder =
    AgentRunsCompanion Function({
      Value<String> id,
      Value<String> conversationId,
      Value<String?> triggerMessageId,
      Value<String> status,
      Value<String> stepsJson,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$AgentRunsTableFilterComposer
    extends Composer<_$AppDatabase, $AgentRunsTable> {
  $$AgentRunsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get triggerMessageId => $composableBuilder(
    column: $table.triggerMessageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stepsJson => $composableBuilder(
    column: $table.stepsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AgentRunsTableOrderingComposer
    extends Composer<_$AppDatabase, $AgentRunsTable> {
  $$AgentRunsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get triggerMessageId => $composableBuilder(
    column: $table.triggerMessageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stepsJson => $composableBuilder(
    column: $table.stepsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AgentRunsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AgentRunsTable> {
  $$AgentRunsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get conversationId => $composableBuilder(
    column: $table.conversationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get triggerMessageId => $composableBuilder(
    column: $table.triggerMessageId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get stepsJson =>
      $composableBuilder(column: $table.stepsJson, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AgentRunsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AgentRunsTable,
          AgentRun,
          $$AgentRunsTableFilterComposer,
          $$AgentRunsTableOrderingComposer,
          $$AgentRunsTableAnnotationComposer,
          $$AgentRunsTableCreateCompanionBuilder,
          $$AgentRunsTableUpdateCompanionBuilder,
          (AgentRun, BaseReferences<_$AppDatabase, $AgentRunsTable, AgentRun>),
          AgentRun,
          PrefetchHooks Function()
        > {
  $$AgentRunsTableTableManager(_$AppDatabase db, $AgentRunsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AgentRunsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AgentRunsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AgentRunsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> conversationId = const Value.absent(),
                Value<String?> triggerMessageId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> stepsJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AgentRunsCompanion(
                id: id,
                conversationId: conversationId,
                triggerMessageId: triggerMessageId,
                status: status,
                stepsJson: stepsJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String conversationId,
                Value<String?> triggerMessageId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> stepsJson = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => AgentRunsCompanion.insert(
                id: id,
                conversationId: conversationId,
                triggerMessageId: triggerMessageId,
                status: status,
                stepsJson: stepsJson,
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

typedef $$AgentRunsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AgentRunsTable,
      AgentRun,
      $$AgentRunsTableFilterComposer,
      $$AgentRunsTableOrderingComposer,
      $$AgentRunsTableAnnotationComposer,
      $$AgentRunsTableCreateCompanionBuilder,
      $$AgentRunsTableUpdateCompanionBuilder,
      (AgentRun, BaseReferences<_$AppDatabase, $AgentRunsTable, AgentRun>),
      AgentRun,
      PrefetchHooks Function()
    >;
typedef $$CompiledSkillsTableCreateCompanionBuilder =
    CompiledSkillsCompanion Function({
      required String skillId,
      required String name,
      required String description,
      Value<String> source,
      required String targetPackage,
      Value<int?> targetVersionCode,
      required String triggerExamplesJson,
      required String parametersSchemaJson,
      required String actionGraphJson,
      Value<String?> webhookConfigJson,
      Value<double> avgLlmCalls,
      Value<int> executionCount,
      Value<int> consecutiveFailures,
      Value<int?> lastExecutedAt,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$CompiledSkillsTableUpdateCompanionBuilder =
    CompiledSkillsCompanion Function({
      Value<String> skillId,
      Value<String> name,
      Value<String> description,
      Value<String> source,
      Value<String> targetPackage,
      Value<int?> targetVersionCode,
      Value<String> triggerExamplesJson,
      Value<String> parametersSchemaJson,
      Value<String> actionGraphJson,
      Value<String?> webhookConfigJson,
      Value<double> avgLlmCalls,
      Value<int> executionCount,
      Value<int> consecutiveFailures,
      Value<int?> lastExecutedAt,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$CompiledSkillsTableFilterComposer
    extends Composer<_$AppDatabase, $CompiledSkillsTable> {
  $$CompiledSkillsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get skillId => $composableBuilder(
    column: $table.skillId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetPackage => $composableBuilder(
    column: $table.targetPackage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetVersionCode => $composableBuilder(
    column: $table.targetVersionCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get triggerExamplesJson => $composableBuilder(
    column: $table.triggerExamplesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parametersSchemaJson => $composableBuilder(
    column: $table.parametersSchemaJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actionGraphJson => $composableBuilder(
    column: $table.actionGraphJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get webhookConfigJson => $composableBuilder(
    column: $table.webhookConfigJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get avgLlmCalls => $composableBuilder(
    column: $table.avgLlmCalls,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get executionCount => $composableBuilder(
    column: $table.executionCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get consecutiveFailures => $composableBuilder(
    column: $table.consecutiveFailures,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastExecutedAt => $composableBuilder(
    column: $table.lastExecutedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CompiledSkillsTableOrderingComposer
    extends Composer<_$AppDatabase, $CompiledSkillsTable> {
  $$CompiledSkillsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get skillId => $composableBuilder(
    column: $table.skillId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetPackage => $composableBuilder(
    column: $table.targetPackage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetVersionCode => $composableBuilder(
    column: $table.targetVersionCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get triggerExamplesJson => $composableBuilder(
    column: $table.triggerExamplesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parametersSchemaJson => $composableBuilder(
    column: $table.parametersSchemaJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actionGraphJson => $composableBuilder(
    column: $table.actionGraphJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get webhookConfigJson => $composableBuilder(
    column: $table.webhookConfigJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get avgLlmCalls => $composableBuilder(
    column: $table.avgLlmCalls,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get executionCount => $composableBuilder(
    column: $table.executionCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get consecutiveFailures => $composableBuilder(
    column: $table.consecutiveFailures,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastExecutedAt => $composableBuilder(
    column: $table.lastExecutedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CompiledSkillsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CompiledSkillsTable> {
  $$CompiledSkillsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get skillId =>
      $composableBuilder(column: $table.skillId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get targetPackage => $composableBuilder(
    column: $table.targetPackage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetVersionCode => $composableBuilder(
    column: $table.targetVersionCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get triggerExamplesJson => $composableBuilder(
    column: $table.triggerExamplesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get parametersSchemaJson => $composableBuilder(
    column: $table.parametersSchemaJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get actionGraphJson => $composableBuilder(
    column: $table.actionGraphJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get webhookConfigJson => $composableBuilder(
    column: $table.webhookConfigJson,
    builder: (column) => column,
  );

  GeneratedColumn<double> get avgLlmCalls => $composableBuilder(
    column: $table.avgLlmCalls,
    builder: (column) => column,
  );

  GeneratedColumn<int> get executionCount => $composableBuilder(
    column: $table.executionCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get consecutiveFailures => $composableBuilder(
    column: $table.consecutiveFailures,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastExecutedAt => $composableBuilder(
    column: $table.lastExecutedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CompiledSkillsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CompiledSkillsTable,
          CompiledSkill,
          $$CompiledSkillsTableFilterComposer,
          $$CompiledSkillsTableOrderingComposer,
          $$CompiledSkillsTableAnnotationComposer,
          $$CompiledSkillsTableCreateCompanionBuilder,
          $$CompiledSkillsTableUpdateCompanionBuilder,
          (
            CompiledSkill,
            BaseReferences<_$AppDatabase, $CompiledSkillsTable, CompiledSkill>,
          ),
          CompiledSkill,
          PrefetchHooks Function()
        > {
  $$CompiledSkillsTableTableManager(
    _$AppDatabase db,
    $CompiledSkillsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CompiledSkillsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CompiledSkillsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CompiledSkillsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> skillId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> targetPackage = const Value.absent(),
                Value<int?> targetVersionCode = const Value.absent(),
                Value<String> triggerExamplesJson = const Value.absent(),
                Value<String> parametersSchemaJson = const Value.absent(),
                Value<String> actionGraphJson = const Value.absent(),
                Value<String?> webhookConfigJson = const Value.absent(),
                Value<double> avgLlmCalls = const Value.absent(),
                Value<int> executionCount = const Value.absent(),
                Value<int> consecutiveFailures = const Value.absent(),
                Value<int?> lastExecutedAt = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CompiledSkillsCompanion(
                skillId: skillId,
                name: name,
                description: description,
                source: source,
                targetPackage: targetPackage,
                targetVersionCode: targetVersionCode,
                triggerExamplesJson: triggerExamplesJson,
                parametersSchemaJson: parametersSchemaJson,
                actionGraphJson: actionGraphJson,
                webhookConfigJson: webhookConfigJson,
                avgLlmCalls: avgLlmCalls,
                executionCount: executionCount,
                consecutiveFailures: consecutiveFailures,
                lastExecutedAt: lastExecutedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String skillId,
                required String name,
                required String description,
                Value<String> source = const Value.absent(),
                required String targetPackage,
                Value<int?> targetVersionCode = const Value.absent(),
                required String triggerExamplesJson,
                required String parametersSchemaJson,
                required String actionGraphJson,
                Value<String?> webhookConfigJson = const Value.absent(),
                Value<double> avgLlmCalls = const Value.absent(),
                Value<int> executionCount = const Value.absent(),
                Value<int> consecutiveFailures = const Value.absent(),
                Value<int?> lastExecutedAt = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => CompiledSkillsCompanion.insert(
                skillId: skillId,
                name: name,
                description: description,
                source: source,
                targetPackage: targetPackage,
                targetVersionCode: targetVersionCode,
                triggerExamplesJson: triggerExamplesJson,
                parametersSchemaJson: parametersSchemaJson,
                actionGraphJson: actionGraphJson,
                webhookConfigJson: webhookConfigJson,
                avgLlmCalls: avgLlmCalls,
                executionCount: executionCount,
                consecutiveFailures: consecutiveFailures,
                lastExecutedAt: lastExecutedAt,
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

typedef $$CompiledSkillsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CompiledSkillsTable,
      CompiledSkill,
      $$CompiledSkillsTableFilterComposer,
      $$CompiledSkillsTableOrderingComposer,
      $$CompiledSkillsTableAnnotationComposer,
      $$CompiledSkillsTableCreateCompanionBuilder,
      $$CompiledSkillsTableUpdateCompanionBuilder,
      (
        CompiledSkill,
        BaseReferences<_$AppDatabase, $CompiledSkillsTable, CompiledSkill>,
      ),
      CompiledSkill,
      PrefetchHooks Function()
    >;
typedef $$ExecutionTracesTableCreateCompanionBuilder =
    ExecutionTracesCompanion Function({
      required String traceId,
      required String normalizedIntent,
      required String intentFingerprint,
      required String primaryPackage,
      Value<int?> appVersionCode,
      required String stepsJson,
      required int llmCallsUsed,
      required String status,
      Value<String?> compiledSkillId,
      Value<bool> uploadedAnonymously,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$ExecutionTracesTableUpdateCompanionBuilder =
    ExecutionTracesCompanion Function({
      Value<String> traceId,
      Value<String> normalizedIntent,
      Value<String> intentFingerprint,
      Value<String> primaryPackage,
      Value<int?> appVersionCode,
      Value<String> stepsJson,
      Value<int> llmCallsUsed,
      Value<String> status,
      Value<String?> compiledSkillId,
      Value<bool> uploadedAnonymously,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$ExecutionTracesTableFilterComposer
    extends Composer<_$AppDatabase, $ExecutionTracesTable> {
  $$ExecutionTracesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get traceId => $composableBuilder(
    column: $table.traceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedIntent => $composableBuilder(
    column: $table.normalizedIntent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get intentFingerprint => $composableBuilder(
    column: $table.intentFingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get primaryPackage => $composableBuilder(
    column: $table.primaryPackage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get appVersionCode => $composableBuilder(
    column: $table.appVersionCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stepsJson => $composableBuilder(
    column: $table.stepsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get llmCallsUsed => $composableBuilder(
    column: $table.llmCallsUsed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get compiledSkillId => $composableBuilder(
    column: $table.compiledSkillId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get uploadedAnonymously => $composableBuilder(
    column: $table.uploadedAnonymously,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExecutionTracesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExecutionTracesTable> {
  $$ExecutionTracesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get traceId => $composableBuilder(
    column: $table.traceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedIntent => $composableBuilder(
    column: $table.normalizedIntent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get intentFingerprint => $composableBuilder(
    column: $table.intentFingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get primaryPackage => $composableBuilder(
    column: $table.primaryPackage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get appVersionCode => $composableBuilder(
    column: $table.appVersionCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stepsJson => $composableBuilder(
    column: $table.stepsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get llmCallsUsed => $composableBuilder(
    column: $table.llmCallsUsed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get compiledSkillId => $composableBuilder(
    column: $table.compiledSkillId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get uploadedAnonymously => $composableBuilder(
    column: $table.uploadedAnonymously,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExecutionTracesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExecutionTracesTable> {
  $$ExecutionTracesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get traceId =>
      $composableBuilder(column: $table.traceId, builder: (column) => column);

  GeneratedColumn<String> get normalizedIntent => $composableBuilder(
    column: $table.normalizedIntent,
    builder: (column) => column,
  );

  GeneratedColumn<String> get intentFingerprint => $composableBuilder(
    column: $table.intentFingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get primaryPackage => $composableBuilder(
    column: $table.primaryPackage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get appVersionCode => $composableBuilder(
    column: $table.appVersionCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stepsJson =>
      $composableBuilder(column: $table.stepsJson, builder: (column) => column);

  GeneratedColumn<int> get llmCallsUsed => $composableBuilder(
    column: $table.llmCallsUsed,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get compiledSkillId => $composableBuilder(
    column: $table.compiledSkillId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get uploadedAnonymously => $composableBuilder(
    column: $table.uploadedAnonymously,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ExecutionTracesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExecutionTracesTable,
          ExecutionTrace,
          $$ExecutionTracesTableFilterComposer,
          $$ExecutionTracesTableOrderingComposer,
          $$ExecutionTracesTableAnnotationComposer,
          $$ExecutionTracesTableCreateCompanionBuilder,
          $$ExecutionTracesTableUpdateCompanionBuilder,
          (
            ExecutionTrace,
            BaseReferences<
              _$AppDatabase,
              $ExecutionTracesTable,
              ExecutionTrace
            >,
          ),
          ExecutionTrace,
          PrefetchHooks Function()
        > {
  $$ExecutionTracesTableTableManager(
    _$AppDatabase db,
    $ExecutionTracesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExecutionTracesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExecutionTracesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExecutionTracesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> traceId = const Value.absent(),
                Value<String> normalizedIntent = const Value.absent(),
                Value<String> intentFingerprint = const Value.absent(),
                Value<String> primaryPackage = const Value.absent(),
                Value<int?> appVersionCode = const Value.absent(),
                Value<String> stepsJson = const Value.absent(),
                Value<int> llmCallsUsed = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> compiledSkillId = const Value.absent(),
                Value<bool> uploadedAnonymously = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExecutionTracesCompanion(
                traceId: traceId,
                normalizedIntent: normalizedIntent,
                intentFingerprint: intentFingerprint,
                primaryPackage: primaryPackage,
                appVersionCode: appVersionCode,
                stepsJson: stepsJson,
                llmCallsUsed: llmCallsUsed,
                status: status,
                compiledSkillId: compiledSkillId,
                uploadedAnonymously: uploadedAnonymously,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String traceId,
                required String normalizedIntent,
                required String intentFingerprint,
                required String primaryPackage,
                Value<int?> appVersionCode = const Value.absent(),
                required String stepsJson,
                required int llmCallsUsed,
                required String status,
                Value<String?> compiledSkillId = const Value.absent(),
                Value<bool> uploadedAnonymously = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ExecutionTracesCompanion.insert(
                traceId: traceId,
                normalizedIntent: normalizedIntent,
                intentFingerprint: intentFingerprint,
                primaryPackage: primaryPackage,
                appVersionCode: appVersionCode,
                stepsJson: stepsJson,
                llmCallsUsed: llmCallsUsed,
                status: status,
                compiledSkillId: compiledSkillId,
                uploadedAnonymously: uploadedAnonymously,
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

typedef $$ExecutionTracesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExecutionTracesTable,
      ExecutionTrace,
      $$ExecutionTracesTableFilterComposer,
      $$ExecutionTracesTableOrderingComposer,
      $$ExecutionTracesTableAnnotationComposer,
      $$ExecutionTracesTableCreateCompanionBuilder,
      $$ExecutionTracesTableUpdateCompanionBuilder,
      (
        ExecutionTrace,
        BaseReferences<_$AppDatabase, $ExecutionTracesTable, ExecutionTrace>,
      ),
      ExecutionTrace,
      PrefetchHooks Function()
    >;
typedef $$SkillDedupCacheTableCreateCompanionBuilder =
    SkillDedupCacheCompanion Function({
      required String skillId,
      required String itemKey,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$SkillDedupCacheTableUpdateCompanionBuilder =
    SkillDedupCacheCompanion Function({
      Value<String> skillId,
      Value<String> itemKey,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$SkillDedupCacheTableFilterComposer
    extends Composer<_$AppDatabase, $SkillDedupCacheTable> {
  $$SkillDedupCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get skillId => $composableBuilder(
    column: $table.skillId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemKey => $composableBuilder(
    column: $table.itemKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SkillDedupCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $SkillDedupCacheTable> {
  $$SkillDedupCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get skillId => $composableBuilder(
    column: $table.skillId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemKey => $composableBuilder(
    column: $table.itemKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SkillDedupCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $SkillDedupCacheTable> {
  $$SkillDedupCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get skillId =>
      $composableBuilder(column: $table.skillId, builder: (column) => column);

  GeneratedColumn<String> get itemKey =>
      $composableBuilder(column: $table.itemKey, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SkillDedupCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SkillDedupCacheTable,
          SkillDedupCacheData,
          $$SkillDedupCacheTableFilterComposer,
          $$SkillDedupCacheTableOrderingComposer,
          $$SkillDedupCacheTableAnnotationComposer,
          $$SkillDedupCacheTableCreateCompanionBuilder,
          $$SkillDedupCacheTableUpdateCompanionBuilder,
          (
            SkillDedupCacheData,
            BaseReferences<
              _$AppDatabase,
              $SkillDedupCacheTable,
              SkillDedupCacheData
            >,
          ),
          SkillDedupCacheData,
          PrefetchHooks Function()
        > {
  $$SkillDedupCacheTableTableManager(
    _$AppDatabase db,
    $SkillDedupCacheTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SkillDedupCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SkillDedupCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SkillDedupCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> skillId = const Value.absent(),
                Value<String> itemKey = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SkillDedupCacheCompanion(
                skillId: skillId,
                itemKey: itemKey,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String skillId,
                required String itemKey,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => SkillDedupCacheCompanion.insert(
                skillId: skillId,
                itemKey: itemKey,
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

typedef $$SkillDedupCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SkillDedupCacheTable,
      SkillDedupCacheData,
      $$SkillDedupCacheTableFilterComposer,
      $$SkillDedupCacheTableOrderingComposer,
      $$SkillDedupCacheTableAnnotationComposer,
      $$SkillDedupCacheTableCreateCompanionBuilder,
      $$SkillDedupCacheTableUpdateCompanionBuilder,
      (
        SkillDedupCacheData,
        BaseReferences<
          _$AppDatabase,
          $SkillDedupCacheTable,
          SkillDedupCacheData
        >,
      ),
      SkillDedupCacheData,
      PrefetchHooks Function()
    >;
typedef $$CommunityPackSyncTableCreateCompanionBuilder =
    CommunityPackSyncCompanion Function({
      required String packageName,
      required int appVersionCode,
      required String etag,
      Value<bool> signatureVerified,
      required int syncedAt,
      Value<int> rowid,
    });
typedef $$CommunityPackSyncTableUpdateCompanionBuilder =
    CommunityPackSyncCompanion Function({
      Value<String> packageName,
      Value<int> appVersionCode,
      Value<String> etag,
      Value<bool> signatureVerified,
      Value<int> syncedAt,
      Value<int> rowid,
    });

class $$CommunityPackSyncTableFilterComposer
    extends Composer<_$AppDatabase, $CommunityPackSyncTable> {
  $$CommunityPackSyncTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get appVersionCode => $composableBuilder(
    column: $table.appVersionCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get etag => $composableBuilder(
    column: $table.etag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get signatureVerified => $composableBuilder(
    column: $table.signatureVerified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CommunityPackSyncTableOrderingComposer
    extends Composer<_$AppDatabase, $CommunityPackSyncTable> {
  $$CommunityPackSyncTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get appVersionCode => $composableBuilder(
    column: $table.appVersionCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get etag => $composableBuilder(
    column: $table.etag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get signatureVerified => $composableBuilder(
    column: $table.signatureVerified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CommunityPackSyncTableAnnotationComposer
    extends Composer<_$AppDatabase, $CommunityPackSyncTable> {
  $$CommunityPackSyncTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get appVersionCode => $composableBuilder(
    column: $table.appVersionCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get etag =>
      $composableBuilder(column: $table.etag, builder: (column) => column);

  GeneratedColumn<bool> get signatureVerified => $composableBuilder(
    column: $table.signatureVerified,
    builder: (column) => column,
  );

  GeneratedColumn<int> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);
}

class $$CommunityPackSyncTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CommunityPackSyncTable,
          CommunityPackSyncData,
          $$CommunityPackSyncTableFilterComposer,
          $$CommunityPackSyncTableOrderingComposer,
          $$CommunityPackSyncTableAnnotationComposer,
          $$CommunityPackSyncTableCreateCompanionBuilder,
          $$CommunityPackSyncTableUpdateCompanionBuilder,
          (
            CommunityPackSyncData,
            BaseReferences<
              _$AppDatabase,
              $CommunityPackSyncTable,
              CommunityPackSyncData
            >,
          ),
          CommunityPackSyncData,
          PrefetchHooks Function()
        > {
  $$CommunityPackSyncTableTableManager(
    _$AppDatabase db,
    $CommunityPackSyncTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CommunityPackSyncTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CommunityPackSyncTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CommunityPackSyncTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> packageName = const Value.absent(),
                Value<int> appVersionCode = const Value.absent(),
                Value<String> etag = const Value.absent(),
                Value<bool> signatureVerified = const Value.absent(),
                Value<int> syncedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CommunityPackSyncCompanion(
                packageName: packageName,
                appVersionCode: appVersionCode,
                etag: etag,
                signatureVerified: signatureVerified,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String packageName,
                required int appVersionCode,
                required String etag,
                Value<bool> signatureVerified = const Value.absent(),
                required int syncedAt,
                Value<int> rowid = const Value.absent(),
              }) => CommunityPackSyncCompanion.insert(
                packageName: packageName,
                appVersionCode: appVersionCode,
                etag: etag,
                signatureVerified: signatureVerified,
                syncedAt: syncedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CommunityPackSyncTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CommunityPackSyncTable,
      CommunityPackSyncData,
      $$CommunityPackSyncTableFilterComposer,
      $$CommunityPackSyncTableOrderingComposer,
      $$CommunityPackSyncTableAnnotationComposer,
      $$CommunityPackSyncTableCreateCompanionBuilder,
      $$CommunityPackSyncTableUpdateCompanionBuilder,
      (
        CommunityPackSyncData,
        BaseReferences<
          _$AppDatabase,
          $CommunityPackSyncTable,
          CommunityPackSyncData
        >,
      ),
      CommunityPackSyncData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ConversationsTableTableManager get conversations =>
      $$ConversationsTableTableManager(_db, _db.conversations);
  $$MessagesTableTableManager get messages =>
      $$MessagesTableTableManager(_db, _db.messages);
  $$PersonasTableTableManager get personas =>
      $$PersonasTableTableManager(_db, _db.personas);
  $$McpServersTableTableManager get mcpServers =>
      $$McpServersTableTableManager(_db, _db.mcpServers);
  $$ProviderConfigsTableTableManager get providerConfigs =>
      $$ProviderConfigsTableTableManager(_db, _db.providerConfigs);
  $$AgentRunsTableTableManager get agentRuns =>
      $$AgentRunsTableTableManager(_db, _db.agentRuns);
  $$CompiledSkillsTableTableManager get compiledSkills =>
      $$CompiledSkillsTableTableManager(_db, _db.compiledSkills);
  $$ExecutionTracesTableTableManager get executionTraces =>
      $$ExecutionTracesTableTableManager(_db, _db.executionTraces);
  $$SkillDedupCacheTableTableManager get skillDedupCache =>
      $$SkillDedupCacheTableTableManager(_db, _db.skillDedupCache);
  $$CommunityPackSyncTableTableManager get communityPackSync =>
      $$CommunityPackSyncTableTableManager(_db, _db.communityPackSync);
}
