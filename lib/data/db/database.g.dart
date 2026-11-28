// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ItemsTable extends Items with TableInfo<$ItemsTable, Item> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ItemKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ItemKind>($ItemsTable.$converterkind);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _folderIdMeta = const VerificationMeta(
    'folderId',
  );
  @override
  late final GeneratedColumn<String> folderId = GeneratedColumn<String>(
    'folder_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SortState, String> sortState =
      GeneratedColumn<String>(
        'sort_state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(SortState.pending.name),
      ).withConverter<SortState>($ItemsTable.$convertersortState);
  @override
  late final GeneratedColumnWithTypeConverter<SortedBy, String> sortedBy =
      GeneratedColumn<String>(
        'sorted_by',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(SortedBy.none.name),
      ).withConverter<SortedBy>($ItemsTable.$convertersortedBy);
  static const VerificationMeta _aiDescriptionMeta = const VerificationMeta(
    'aiDescription',
  );
  @override
  late final GeneratedColumn<String> aiDescription = GeneratedColumn<String>(
    'ai_description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _transcriptMeta = const VerificationMeta(
    'transcript',
  );
  @override
  late final GeneratedColumn<String> transcript = GeneratedColumn<String>(
    'transcript',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coverPathMeta = const VerificationMeta(
    'coverPath',
  );
  @override
  late final GeneratedColumn<String> coverPath = GeneratedColumn<String>(
    'cover_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _previewTextMeta = const VerificationMeta(
    'previewText',
  );
  @override
  late final GeneratedColumn<String> previewText = GeneratedColumn<String>(
    'preview_text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _previewSiteMeta = const VerificationMeta(
    'previewSite',
  );
  @override
  late final GeneratedColumn<String> previewSite = GeneratedColumn<String>(
    'preview_site',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _previewAuthorMeta = const VerificationMeta(
    'previewAuthor',
  );
  @override
  late final GeneratedColumn<String> previewAuthor = GeneratedColumn<String>(
    'preview_author',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _previewAtMeta = const VerificationMeta(
    'previewAt',
  );
  @override
  late final GeneratedColumn<DateTime> previewAt = GeneratedColumn<DateTime>(
    'preview_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _placeNameMeta = const VerificationMeta(
    'placeName',
  );
  @override
  late final GeneratedColumn<String> placeName = GeneratedColumn<String>(
    'place_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reminderAtMeta = const VerificationMeta(
    'reminderAt',
  );
  @override
  late final GeneratedColumn<DateTime> reminderAt = GeneratedColumn<DateTime>(
    'reminder_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PlaceReminderKind?, String>
  remindPlace = GeneratedColumn<String>(
    'remind_place',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<PlaceReminderKind?>($ItemsTable.$converterremindPlacen);
  static const VerificationMeta _remindLatitudeMeta = const VerificationMeta(
    'remindLatitude',
  );
  @override
  late final GeneratedColumn<double> remindLatitude = GeneratedColumn<double>(
    'remind_latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remindLongitudeMeta = const VerificationMeta(
    'remindLongitude',
  );
  @override
  late final GeneratedColumn<double> remindLongitude = GeneratedColumn<double>(
    'remind_longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remindPlaceNameMeta = const VerificationMeta(
    'remindPlaceName',
  );
  @override
  late final GeneratedColumn<String> remindPlaceName = GeneratedColumn<String>(
    'remind_place_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remindPlaceRefMeta = const VerificationMeta(
    'remindPlaceRef',
  );
  @override
  late final GeneratedColumn<String> remindPlaceRef = GeneratedColumn<String>(
    'remind_place_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remindPlaceDayMeta = const VerificationMeta(
    'remindPlaceDay',
  );
  @override
  late final GeneratedColumn<DateTime> remindPlaceDay =
      GeneratedColumn<DateTime>(
        'remind_place_day',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _pinnedAtMeta = const VerificationMeta(
    'pinnedAt',
  );
  @override
  late final GeneratedColumn<DateTime> pinnedAt = GeneratedColumn<DateTime>(
    'pinned_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _documentMeta = const VerificationMeta(
    'document',
  );
  @override
  late final GeneratedColumn<String> document = GeneratedColumn<String>(
    'document',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleAutoMeta = const VerificationMeta(
    'titleAuto',
  );
  @override
  late final GeneratedColumn<bool> titleAuto = GeneratedColumn<bool>(
    'title_auto',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("title_auto" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _noticeAtMeta = const VerificationMeta(
    'noticeAt',
  );
  @override
  late final GeneratedColumn<DateTime> noticeAt = GeneratedColumn<DateTime>(
    'notice_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _openedAtMeta = const VerificationMeta(
    'openedAt',
  );
  @override
  late final GeneratedColumn<DateTime> openedAt = GeneratedColumn<DateTime>(
    'opened_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _goneAtMeta = const VerificationMeta('goneAt');
  @override
  late final GeneratedColumn<DateTime> goneAt = GeneratedColumn<DateTime>(
    'gone_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _goneKeptMeta = const VerificationMeta(
    'goneKept',
  );
  @override
  late final GeneratedColumn<bool> goneKept = GeneratedColumn<bool>(
    'gone_kept',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("gone_kept" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _linkCheckedAtMeta = const VerificationMeta(
    'linkCheckedAt',
  );
  @override
  late final GeneratedColumn<DateTime> linkCheckedAt =
      GeneratedColumn<DateTime>(
        'link_checked_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _readPositionMeta = const VerificationMeta(
    'readPosition',
  );
  @override
  late final GeneratedColumn<double> readPosition = GeneratedColumn<double>(
    'read_position',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _propertiesMeta = const VerificationMeta(
    'properties',
  );
  @override
  late final GeneratedColumn<String> properties = GeneratedColumn<String>(
    'properties',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _factsTextMeta = const VerificationMeta(
    'factsText',
  );
  @override
  late final GeneratedColumn<String> factsText = GeneratedColumn<String>(
    'facts_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    title,
    body,
    url,
    folderId,
    sortState,
    sortedBy,
    aiDescription,
    transcript,
    coverPath,
    previewText,
    previewSite,
    previewAuthor,
    durationSeconds,
    previewAt,
    latitude,
    longitude,
    placeName,
    reminderAt,
    remindPlace,
    remindLatitude,
    remindLongitude,
    remindPlaceName,
    remindPlaceRef,
    remindPlaceDay,
    pinnedAt,
    document,
    titleAuto,
    noticeAt,
    openedAt,
    goneAt,
    goneKept,
    linkCheckedAt,
    readPosition,
    properties,
    factsText,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'items';
  @override
  VerificationContext validateIntegrity(
    Insertable<Item> instance, {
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
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    }
    if (data.containsKey('folder_id')) {
      context.handle(
        _folderIdMeta,
        folderId.isAcceptableOrUnknown(data['folder_id']!, _folderIdMeta),
      );
    }
    if (data.containsKey('ai_description')) {
      context.handle(
        _aiDescriptionMeta,
        aiDescription.isAcceptableOrUnknown(
          data['ai_description']!,
          _aiDescriptionMeta,
        ),
      );
    }
    if (data.containsKey('transcript')) {
      context.handle(
        _transcriptMeta,
        transcript.isAcceptableOrUnknown(data['transcript']!, _transcriptMeta),
      );
    }
    if (data.containsKey('cover_path')) {
      context.handle(
        _coverPathMeta,
        coverPath.isAcceptableOrUnknown(data['cover_path']!, _coverPathMeta),
      );
    }
    if (data.containsKey('preview_text')) {
      context.handle(
        _previewTextMeta,
        previewText.isAcceptableOrUnknown(
          data['preview_text']!,
          _previewTextMeta,
        ),
      );
    }
    if (data.containsKey('preview_site')) {
      context.handle(
        _previewSiteMeta,
        previewSite.isAcceptableOrUnknown(
          data['preview_site']!,
          _previewSiteMeta,
        ),
      );
    }
    if (data.containsKey('preview_author')) {
      context.handle(
        _previewAuthorMeta,
        previewAuthor.isAcceptableOrUnknown(
          data['preview_author']!,
          _previewAuthorMeta,
        ),
      );
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('preview_at')) {
      context.handle(
        _previewAtMeta,
        previewAt.isAcceptableOrUnknown(data['preview_at']!, _previewAtMeta),
      );
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    }
    if (data.containsKey('place_name')) {
      context.handle(
        _placeNameMeta,
        placeName.isAcceptableOrUnknown(data['place_name']!, _placeNameMeta),
      );
    }
    if (data.containsKey('reminder_at')) {
      context.handle(
        _reminderAtMeta,
        reminderAt.isAcceptableOrUnknown(data['reminder_at']!, _reminderAtMeta),
      );
    }
    if (data.containsKey('remind_latitude')) {
      context.handle(
        _remindLatitudeMeta,
        remindLatitude.isAcceptableOrUnknown(
          data['remind_latitude']!,
          _remindLatitudeMeta,
        ),
      );
    }
    if (data.containsKey('remind_longitude')) {
      context.handle(
        _remindLongitudeMeta,
        remindLongitude.isAcceptableOrUnknown(
          data['remind_longitude']!,
          _remindLongitudeMeta,
        ),
      );
    }
    if (data.containsKey('remind_place_name')) {
      context.handle(
        _remindPlaceNameMeta,
        remindPlaceName.isAcceptableOrUnknown(
          data['remind_place_name']!,
          _remindPlaceNameMeta,
        ),
      );
    }
    if (data.containsKey('remind_place_ref')) {
      context.handle(
        _remindPlaceRefMeta,
        remindPlaceRef.isAcceptableOrUnknown(
          data['remind_place_ref']!,
          _remindPlaceRefMeta,
        ),
      );
    }
    if (data.containsKey('remind_place_day')) {
      context.handle(
        _remindPlaceDayMeta,
        remindPlaceDay.isAcceptableOrUnknown(
          data['remind_place_day']!,
          _remindPlaceDayMeta,
        ),
      );
    }
    if (data.containsKey('pinned_at')) {
      context.handle(
        _pinnedAtMeta,
        pinnedAt.isAcceptableOrUnknown(data['pinned_at']!, _pinnedAtMeta),
      );
    }
    if (data.containsKey('document')) {
      context.handle(
        _documentMeta,
        document.isAcceptableOrUnknown(data['document']!, _documentMeta),
      );
    }
    if (data.containsKey('title_auto')) {
      context.handle(
        _titleAutoMeta,
        titleAuto.isAcceptableOrUnknown(data['title_auto']!, _titleAutoMeta),
      );
    }
    if (data.containsKey('notice_at')) {
      context.handle(
        _noticeAtMeta,
        noticeAt.isAcceptableOrUnknown(data['notice_at']!, _noticeAtMeta),
      );
    }
    if (data.containsKey('opened_at')) {
      context.handle(
        _openedAtMeta,
        openedAt.isAcceptableOrUnknown(data['opened_at']!, _openedAtMeta),
      );
    }
    if (data.containsKey('gone_at')) {
      context.handle(
        _goneAtMeta,
        goneAt.isAcceptableOrUnknown(data['gone_at']!, _goneAtMeta),
      );
    }
    if (data.containsKey('gone_kept')) {
      context.handle(
        _goneKeptMeta,
        goneKept.isAcceptableOrUnknown(data['gone_kept']!, _goneKeptMeta),
      );
    }
    if (data.containsKey('link_checked_at')) {
      context.handle(
        _linkCheckedAtMeta,
        linkCheckedAt.isAcceptableOrUnknown(
          data['link_checked_at']!,
          _linkCheckedAtMeta,
        ),
      );
    }
    if (data.containsKey('read_position')) {
      context.handle(
        _readPositionMeta,
        readPosition.isAcceptableOrUnknown(
          data['read_position']!,
          _readPositionMeta,
        ),
      );
    }
    if (data.containsKey('properties')) {
      context.handle(
        _propertiesMeta,
        properties.isAcceptableOrUnknown(data['properties']!, _propertiesMeta),
      );
    }
    if (data.containsKey('facts_text')) {
      context.handle(
        _factsTextMeta,
        factsText.isAcceptableOrUnknown(data['facts_text']!, _factsTextMeta),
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
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Item map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Item(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: $ItemsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      ),
      folderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder_id'],
      ),
      sortState: $ItemsTable.$convertersortState.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sort_state'],
        )!,
      ),
      sortedBy: $ItemsTable.$convertersortedBy.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sorted_by'],
        )!,
      ),
      aiDescription: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_description'],
      ),
      transcript: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transcript'],
      ),
      coverPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_path'],
      ),
      previewText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preview_text'],
      ),
      previewSite: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preview_site'],
      ),
      previewAuthor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preview_author'],
      ),
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      ),
      previewAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}preview_at'],
      ),
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      ),
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      ),
      placeName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place_name'],
      ),
      reminderAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reminder_at'],
      ),
      remindPlace: $ItemsTable.$converterremindPlacen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}remind_place'],
        ),
      ),
      remindLatitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}remind_latitude'],
      ),
      remindLongitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}remind_longitude'],
      ),
      remindPlaceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remind_place_name'],
      ),
      remindPlaceRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remind_place_ref'],
      ),
      remindPlaceDay: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}remind_place_day'],
      ),
      pinnedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}pinned_at'],
      ),
      document: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document'],
      ),
      titleAuto: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}title_auto'],
      )!,
      noticeAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}notice_at'],
      ),
      openedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}opened_at'],
      ),
      goneAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}gone_at'],
      ),
      goneKept: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}gone_kept'],
      )!,
      linkCheckedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}link_checked_at'],
      ),
      readPosition: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}read_position'],
      ),
      properties: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}properties'],
      ),
      factsText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}facts_text'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $ItemsTable createAlias(String alias) {
    return $ItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ItemKind, String, String> $converterkind =
      const EnumNameConverter<ItemKind>(ItemKind.values);
  static JsonTypeConverter2<SortState, String, String> $convertersortState =
      const EnumNameConverter<SortState>(SortState.values);
  static JsonTypeConverter2<SortedBy, String, String> $convertersortedBy =
      const EnumNameConverter<SortedBy>(SortedBy.values);
  static JsonTypeConverter2<PlaceReminderKind, String, String>
  $converterremindPlace = const EnumNameConverter<PlaceReminderKind>(
    PlaceReminderKind.values,
  );
  static JsonTypeConverter2<PlaceReminderKind?, String?, String?>
  $converterremindPlacen = JsonTypeConverter2.asNullable($converterremindPlace);
}

class Item extends DataClass implements Insertable<Item> {
  final String id;
  final ItemKind kind;
  final String title;
  final String body;
  final String? url;
  final String? folderId;
  final SortState sortState;
  final SortedBy sortedBy;

  /// Описание от ИИ: ищется, но не показывается как текст вещи.
  final String? aiDescription;
  final String? transcript;

  /// Превью ссылки или ролика: обложка (путь от папки приложения), описание
  /// страницы, имя сайта, автор ролика и длина. Пишет `LinkPreviewService`.
  final String? coverPath;
  final String? previewText;
  final String? previewSite;
  final String? previewAuthor;
  final int? durationSeconds;

  /// Когда превью загружено. Пусто — ещё не пробовали или сеть не ответила.
  final DateTime? previewAt;

  /// Где вещь сохранена: координаты и человеческое название места («Ботаника, Кишинёв»).
  /// Пусто — место не разрешено, выключено в настройках или вещь пришла из бота.
  final double? latitude;
  final double? longitude;
  final String? placeName;
  final DateTime? reminderAt;

  /// Напоминание по месту (схема v8): вид и, у точки, координаты с названием.
  /// Срабатывает один раз при входе в круг и снимается, как «Готово».
  final PlaceReminderKind? remindPlace;
  final double? remindLatitude;
  final double? remindLongitude;
  final String? remindPlaceName;

  /// Своё место из «Мест» (схема v16): его id, когда напоминание у одного места, а не у вида.
  final String? remindPlaceRef;

  /// День, в который напоминание по месту действует (v16): «завтра буду проходить мимо магазина».
  /// Прошёл — напоминание снимается. Пусто — любой день.
  final DateTime? remindPlaceDay;

  /// Когда закреплена наверху главной (v18); null — не закреплена. В файле — свойство `pinned`.
  final DateTime? pinnedAt;

  /// Исходный текст файла холста (`.canvas`, JSON) или базы (`.base`, YAML) — v19.
  /// У таких заметок `body` — только текст для поиска и ленты, файл пишется из этого поля.
  final String? document;

  /// Заголовок дало приложение («Фото от 20 августа», имя файла), а не человек (v20).
  /// Голый файл в хранилище переименовывается только своим названием: подпись его не трогает.
  /// В файл не идёт.
  final bool titleAuto;

  /// С какого времени заметка закреплена в уведомлениях: тихое уведомление в строке состояния
  /// и на экране блокировки, пока не уберут. Своё у каждого телефона — в файл не идёт.
  final DateTime? noticeAt;

  /// Когда заметку последний раз открывали (v8): «ни разу не открыто» в очереди и сводке.
  /// В файл хранилища не идёт — это след чтения, а не заметка.
  final DateTime? openedAt;

  /// Ссылка больше не открывается (v10): сайт ответил 404 или 410, либо адреса нет.
  /// [goneKept] — человек решил оставить копию, в «Битых ссылках» её больше нет.
  /// [linkCheckedAt] — когда проверка ссылок ходила по адресу. В файл хранилища не идут.
  final DateTime? goneAt;
  final bool goneKept;
  final DateTime? linkCheckedAt;

  /// Где остановился в читалке: доля прокрутки от 0 до 1. Тоже след чтения, не заметка.
  final double? readPosition;

  /// Свойства из файла заметки, которых Stowa не знает (aliases, rating…), одной картой
  /// в JSON: возвращаются в файл как были. Свойств нет — null.
  final String? properties;

  /// Текст фактов одной строкой: его индексирует поиск. Пишет `FactsPipeline`.
  final String factsText;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const Item({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    this.url,
    this.folderId,
    required this.sortState,
    required this.sortedBy,
    this.aiDescription,
    this.transcript,
    this.coverPath,
    this.previewText,
    this.previewSite,
    this.previewAuthor,
    this.durationSeconds,
    this.previewAt,
    this.latitude,
    this.longitude,
    this.placeName,
    this.reminderAt,
    this.remindPlace,
    this.remindLatitude,
    this.remindLongitude,
    this.remindPlaceName,
    this.remindPlaceRef,
    this.remindPlaceDay,
    this.pinnedAt,
    this.document,
    required this.titleAuto,
    this.noticeAt,
    this.openedAt,
    this.goneAt,
    required this.goneKept,
    this.linkCheckedAt,
    this.readPosition,
    this.properties,
    required this.factsText,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['kind'] = Variable<String>($ItemsTable.$converterkind.toSql(kind));
    }
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    if (!nullToAbsent || url != null) {
      map['url'] = Variable<String>(url);
    }
    if (!nullToAbsent || folderId != null) {
      map['folder_id'] = Variable<String>(folderId);
    }
    {
      map['sort_state'] = Variable<String>(
        $ItemsTable.$convertersortState.toSql(sortState),
      );
    }
    {
      map['sorted_by'] = Variable<String>(
        $ItemsTable.$convertersortedBy.toSql(sortedBy),
      );
    }
    if (!nullToAbsent || aiDescription != null) {
      map['ai_description'] = Variable<String>(aiDescription);
    }
    if (!nullToAbsent || transcript != null) {
      map['transcript'] = Variable<String>(transcript);
    }
    if (!nullToAbsent || coverPath != null) {
      map['cover_path'] = Variable<String>(coverPath);
    }
    if (!nullToAbsent || previewText != null) {
      map['preview_text'] = Variable<String>(previewText);
    }
    if (!nullToAbsent || previewSite != null) {
      map['preview_site'] = Variable<String>(previewSite);
    }
    if (!nullToAbsent || previewAuthor != null) {
      map['preview_author'] = Variable<String>(previewAuthor);
    }
    if (!nullToAbsent || durationSeconds != null) {
      map['duration_seconds'] = Variable<int>(durationSeconds);
    }
    if (!nullToAbsent || previewAt != null) {
      map['preview_at'] = Variable<DateTime>(previewAt);
    }
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    if (!nullToAbsent || placeName != null) {
      map['place_name'] = Variable<String>(placeName);
    }
    if (!nullToAbsent || reminderAt != null) {
      map['reminder_at'] = Variable<DateTime>(reminderAt);
    }
    if (!nullToAbsent || remindPlace != null) {
      map['remind_place'] = Variable<String>(
        $ItemsTable.$converterremindPlacen.toSql(remindPlace),
      );
    }
    if (!nullToAbsent || remindLatitude != null) {
      map['remind_latitude'] = Variable<double>(remindLatitude);
    }
    if (!nullToAbsent || remindLongitude != null) {
      map['remind_longitude'] = Variable<double>(remindLongitude);
    }
    if (!nullToAbsent || remindPlaceName != null) {
      map['remind_place_name'] = Variable<String>(remindPlaceName);
    }
    if (!nullToAbsent || remindPlaceRef != null) {
      map['remind_place_ref'] = Variable<String>(remindPlaceRef);
    }
    if (!nullToAbsent || remindPlaceDay != null) {
      map['remind_place_day'] = Variable<DateTime>(remindPlaceDay);
    }
    if (!nullToAbsent || pinnedAt != null) {
      map['pinned_at'] = Variable<DateTime>(pinnedAt);
    }
    if (!nullToAbsent || document != null) {
      map['document'] = Variable<String>(document);
    }
    map['title_auto'] = Variable<bool>(titleAuto);
    if (!nullToAbsent || noticeAt != null) {
      map['notice_at'] = Variable<DateTime>(noticeAt);
    }
    if (!nullToAbsent || openedAt != null) {
      map['opened_at'] = Variable<DateTime>(openedAt);
    }
    if (!nullToAbsent || goneAt != null) {
      map['gone_at'] = Variable<DateTime>(goneAt);
    }
    map['gone_kept'] = Variable<bool>(goneKept);
    if (!nullToAbsent || linkCheckedAt != null) {
      map['link_checked_at'] = Variable<DateTime>(linkCheckedAt);
    }
    if (!nullToAbsent || readPosition != null) {
      map['read_position'] = Variable<double>(readPosition);
    }
    if (!nullToAbsent || properties != null) {
      map['properties'] = Variable<String>(properties);
    }
    map['facts_text'] = Variable<String>(factsText);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  ItemsCompanion toCompanion(bool nullToAbsent) {
    return ItemsCompanion(
      id: Value(id),
      kind: Value(kind),
      title: Value(title),
      body: Value(body),
      url: url == null && nullToAbsent ? const Value.absent() : Value(url),
      folderId: folderId == null && nullToAbsent
          ? const Value.absent()
          : Value(folderId),
      sortState: Value(sortState),
      sortedBy: Value(sortedBy),
      aiDescription: aiDescription == null && nullToAbsent
          ? const Value.absent()
          : Value(aiDescription),
      transcript: transcript == null && nullToAbsent
          ? const Value.absent()
          : Value(transcript),
      coverPath: coverPath == null && nullToAbsent
          ? const Value.absent()
          : Value(coverPath),
      previewText: previewText == null && nullToAbsent
          ? const Value.absent()
          : Value(previewText),
      previewSite: previewSite == null && nullToAbsent
          ? const Value.absent()
          : Value(previewSite),
      previewAuthor: previewAuthor == null && nullToAbsent
          ? const Value.absent()
          : Value(previewAuthor),
      durationSeconds: durationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSeconds),
      previewAt: previewAt == null && nullToAbsent
          ? const Value.absent()
          : Value(previewAt),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
      placeName: placeName == null && nullToAbsent
          ? const Value.absent()
          : Value(placeName),
      reminderAt: reminderAt == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderAt),
      remindPlace: remindPlace == null && nullToAbsent
          ? const Value.absent()
          : Value(remindPlace),
      remindLatitude: remindLatitude == null && nullToAbsent
          ? const Value.absent()
          : Value(remindLatitude),
      remindLongitude: remindLongitude == null && nullToAbsent
          ? const Value.absent()
          : Value(remindLongitude),
      remindPlaceName: remindPlaceName == null && nullToAbsent
          ? const Value.absent()
          : Value(remindPlaceName),
      remindPlaceRef: remindPlaceRef == null && nullToAbsent
          ? const Value.absent()
          : Value(remindPlaceRef),
      remindPlaceDay: remindPlaceDay == null && nullToAbsent
          ? const Value.absent()
          : Value(remindPlaceDay),
      pinnedAt: pinnedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(pinnedAt),
      document: document == null && nullToAbsent
          ? const Value.absent()
          : Value(document),
      titleAuto: Value(titleAuto),
      noticeAt: noticeAt == null && nullToAbsent
          ? const Value.absent()
          : Value(noticeAt),
      openedAt: openedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(openedAt),
      goneAt: goneAt == null && nullToAbsent
          ? const Value.absent()
          : Value(goneAt),
      goneKept: Value(goneKept),
      linkCheckedAt: linkCheckedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(linkCheckedAt),
      readPosition: readPosition == null && nullToAbsent
          ? const Value.absent()
          : Value(readPosition),
      properties: properties == null && nullToAbsent
          ? const Value.absent()
          : Value(properties),
      factsText: Value(factsText),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Item.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Item(
      id: serializer.fromJson<String>(json['id']),
      kind: $ItemsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      url: serializer.fromJson<String?>(json['url']),
      folderId: serializer.fromJson<String?>(json['folderId']),
      sortState: $ItemsTable.$convertersortState.fromJson(
        serializer.fromJson<String>(json['sortState']),
      ),
      sortedBy: $ItemsTable.$convertersortedBy.fromJson(
        serializer.fromJson<String>(json['sortedBy']),
      ),
      aiDescription: serializer.fromJson<String?>(json['aiDescription']),
      transcript: serializer.fromJson<String?>(json['transcript']),
      coverPath: serializer.fromJson<String?>(json['coverPath']),
      previewText: serializer.fromJson<String?>(json['previewText']),
      previewSite: serializer.fromJson<String?>(json['previewSite']),
      previewAuthor: serializer.fromJson<String?>(json['previewAuthor']),
      durationSeconds: serializer.fromJson<int?>(json['durationSeconds']),
      previewAt: serializer.fromJson<DateTime?>(json['previewAt']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      placeName: serializer.fromJson<String?>(json['placeName']),
      reminderAt: serializer.fromJson<DateTime?>(json['reminderAt']),
      remindPlace: $ItemsTable.$converterremindPlacen.fromJson(
        serializer.fromJson<String?>(json['remindPlace']),
      ),
      remindLatitude: serializer.fromJson<double?>(json['remindLatitude']),
      remindLongitude: serializer.fromJson<double?>(json['remindLongitude']),
      remindPlaceName: serializer.fromJson<String?>(json['remindPlaceName']),
      remindPlaceRef: serializer.fromJson<String?>(json['remindPlaceRef']),
      remindPlaceDay: serializer.fromJson<DateTime?>(json['remindPlaceDay']),
      pinnedAt: serializer.fromJson<DateTime?>(json['pinnedAt']),
      document: serializer.fromJson<String?>(json['document']),
      titleAuto: serializer.fromJson<bool>(json['titleAuto']),
      noticeAt: serializer.fromJson<DateTime?>(json['noticeAt']),
      openedAt: serializer.fromJson<DateTime?>(json['openedAt']),
      goneAt: serializer.fromJson<DateTime?>(json['goneAt']),
      goneKept: serializer.fromJson<bool>(json['goneKept']),
      linkCheckedAt: serializer.fromJson<DateTime?>(json['linkCheckedAt']),
      readPosition: serializer.fromJson<double?>(json['readPosition']),
      properties: serializer.fromJson<String?>(json['properties']),
      factsText: serializer.fromJson<String>(json['factsText']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(
        $ItemsTable.$converterkind.toJson(kind),
      ),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'url': serializer.toJson<String?>(url),
      'folderId': serializer.toJson<String?>(folderId),
      'sortState': serializer.toJson<String>(
        $ItemsTable.$convertersortState.toJson(sortState),
      ),
      'sortedBy': serializer.toJson<String>(
        $ItemsTable.$convertersortedBy.toJson(sortedBy),
      ),
      'aiDescription': serializer.toJson<String?>(aiDescription),
      'transcript': serializer.toJson<String?>(transcript),
      'coverPath': serializer.toJson<String?>(coverPath),
      'previewText': serializer.toJson<String?>(previewText),
      'previewSite': serializer.toJson<String?>(previewSite),
      'previewAuthor': serializer.toJson<String?>(previewAuthor),
      'durationSeconds': serializer.toJson<int?>(durationSeconds),
      'previewAt': serializer.toJson<DateTime?>(previewAt),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'placeName': serializer.toJson<String?>(placeName),
      'reminderAt': serializer.toJson<DateTime?>(reminderAt),
      'remindPlace': serializer.toJson<String?>(
        $ItemsTable.$converterremindPlacen.toJson(remindPlace),
      ),
      'remindLatitude': serializer.toJson<double?>(remindLatitude),
      'remindLongitude': serializer.toJson<double?>(remindLongitude),
      'remindPlaceName': serializer.toJson<String?>(remindPlaceName),
      'remindPlaceRef': serializer.toJson<String?>(remindPlaceRef),
      'remindPlaceDay': serializer.toJson<DateTime?>(remindPlaceDay),
      'pinnedAt': serializer.toJson<DateTime?>(pinnedAt),
      'document': serializer.toJson<String?>(document),
      'titleAuto': serializer.toJson<bool>(titleAuto),
      'noticeAt': serializer.toJson<DateTime?>(noticeAt),
      'openedAt': serializer.toJson<DateTime?>(openedAt),
      'goneAt': serializer.toJson<DateTime?>(goneAt),
      'goneKept': serializer.toJson<bool>(goneKept),
      'linkCheckedAt': serializer.toJson<DateTime?>(linkCheckedAt),
      'readPosition': serializer.toJson<double?>(readPosition),
      'properties': serializer.toJson<String?>(properties),
      'factsText': serializer.toJson<String>(factsText),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Item copyWith({
    String? id,
    ItemKind? kind,
    String? title,
    String? body,
    Value<String?> url = const Value.absent(),
    Value<String?> folderId = const Value.absent(),
    SortState? sortState,
    SortedBy? sortedBy,
    Value<String?> aiDescription = const Value.absent(),
    Value<String?> transcript = const Value.absent(),
    Value<String?> coverPath = const Value.absent(),
    Value<String?> previewText = const Value.absent(),
    Value<String?> previewSite = const Value.absent(),
    Value<String?> previewAuthor = const Value.absent(),
    Value<int?> durationSeconds = const Value.absent(),
    Value<DateTime?> previewAt = const Value.absent(),
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
    Value<String?> placeName = const Value.absent(),
    Value<DateTime?> reminderAt = const Value.absent(),
    Value<PlaceReminderKind?> remindPlace = const Value.absent(),
    Value<double?> remindLatitude = const Value.absent(),
    Value<double?> remindLongitude = const Value.absent(),
    Value<String?> remindPlaceName = const Value.absent(),
    Value<String?> remindPlaceRef = const Value.absent(),
    Value<DateTime?> remindPlaceDay = const Value.absent(),
    Value<DateTime?> pinnedAt = const Value.absent(),
    Value<String?> document = const Value.absent(),
    bool? titleAuto,
    Value<DateTime?> noticeAt = const Value.absent(),
    Value<DateTime?> openedAt = const Value.absent(),
    Value<DateTime?> goneAt = const Value.absent(),
    bool? goneKept,
    Value<DateTime?> linkCheckedAt = const Value.absent(),
    Value<double?> readPosition = const Value.absent(),
    Value<String?> properties = const Value.absent(),
    String? factsText,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => Item(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    title: title ?? this.title,
    body: body ?? this.body,
    url: url.present ? url.value : this.url,
    folderId: folderId.present ? folderId.value : this.folderId,
    sortState: sortState ?? this.sortState,
    sortedBy: sortedBy ?? this.sortedBy,
    aiDescription: aiDescription.present
        ? aiDescription.value
        : this.aiDescription,
    transcript: transcript.present ? transcript.value : this.transcript,
    coverPath: coverPath.present ? coverPath.value : this.coverPath,
    previewText: previewText.present ? previewText.value : this.previewText,
    previewSite: previewSite.present ? previewSite.value : this.previewSite,
    previewAuthor: previewAuthor.present
        ? previewAuthor.value
        : this.previewAuthor,
    durationSeconds: durationSeconds.present
        ? durationSeconds.value
        : this.durationSeconds,
    previewAt: previewAt.present ? previewAt.value : this.previewAt,
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
    placeName: placeName.present ? placeName.value : this.placeName,
    reminderAt: reminderAt.present ? reminderAt.value : this.reminderAt,
    remindPlace: remindPlace.present ? remindPlace.value : this.remindPlace,
    remindLatitude: remindLatitude.present
        ? remindLatitude.value
        : this.remindLatitude,
    remindLongitude: remindLongitude.present
        ? remindLongitude.value
        : this.remindLongitude,
    remindPlaceName: remindPlaceName.present
        ? remindPlaceName.value
        : this.remindPlaceName,
    remindPlaceRef: remindPlaceRef.present
        ? remindPlaceRef.value
        : this.remindPlaceRef,
    remindPlaceDay: remindPlaceDay.present
        ? remindPlaceDay.value
        : this.remindPlaceDay,
    pinnedAt: pinnedAt.present ? pinnedAt.value : this.pinnedAt,
    document: document.present ? document.value : this.document,
    titleAuto: titleAuto ?? this.titleAuto,
    noticeAt: noticeAt.present ? noticeAt.value : this.noticeAt,
    openedAt: openedAt.present ? openedAt.value : this.openedAt,
    goneAt: goneAt.present ? goneAt.value : this.goneAt,
    goneKept: goneKept ?? this.goneKept,
    linkCheckedAt: linkCheckedAt.present
        ? linkCheckedAt.value
        : this.linkCheckedAt,
    readPosition: readPosition.present ? readPosition.value : this.readPosition,
    properties: properties.present ? properties.value : this.properties,
    factsText: factsText ?? this.factsText,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Item copyWithCompanion(ItemsCompanion data) {
    return Item(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      url: data.url.present ? data.url.value : this.url,
      folderId: data.folderId.present ? data.folderId.value : this.folderId,
      sortState: data.sortState.present ? data.sortState.value : this.sortState,
      sortedBy: data.sortedBy.present ? data.sortedBy.value : this.sortedBy,
      aiDescription: data.aiDescription.present
          ? data.aiDescription.value
          : this.aiDescription,
      transcript: data.transcript.present
          ? data.transcript.value
          : this.transcript,
      coverPath: data.coverPath.present ? data.coverPath.value : this.coverPath,
      previewText: data.previewText.present
          ? data.previewText.value
          : this.previewText,
      previewSite: data.previewSite.present
          ? data.previewSite.value
          : this.previewSite,
      previewAuthor: data.previewAuthor.present
          ? data.previewAuthor.value
          : this.previewAuthor,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      previewAt: data.previewAt.present ? data.previewAt.value : this.previewAt,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      placeName: data.placeName.present ? data.placeName.value : this.placeName,
      reminderAt: data.reminderAt.present
          ? data.reminderAt.value
          : this.reminderAt,
      remindPlace: data.remindPlace.present
          ? data.remindPlace.value
          : this.remindPlace,
      remindLatitude: data.remindLatitude.present
          ? data.remindLatitude.value
          : this.remindLatitude,
      remindLongitude: data.remindLongitude.present
          ? data.remindLongitude.value
          : this.remindLongitude,
      remindPlaceName: data.remindPlaceName.present
          ? data.remindPlaceName.value
          : this.remindPlaceName,
      remindPlaceRef: data.remindPlaceRef.present
          ? data.remindPlaceRef.value
          : this.remindPlaceRef,
      remindPlaceDay: data.remindPlaceDay.present
          ? data.remindPlaceDay.value
          : this.remindPlaceDay,
      pinnedAt: data.pinnedAt.present ? data.pinnedAt.value : this.pinnedAt,
      document: data.document.present ? data.document.value : this.document,
      titleAuto: data.titleAuto.present ? data.titleAuto.value : this.titleAuto,
      noticeAt: data.noticeAt.present ? data.noticeAt.value : this.noticeAt,
      openedAt: data.openedAt.present ? data.openedAt.value : this.openedAt,
      goneAt: data.goneAt.present ? data.goneAt.value : this.goneAt,
      goneKept: data.goneKept.present ? data.goneKept.value : this.goneKept,
      linkCheckedAt: data.linkCheckedAt.present
          ? data.linkCheckedAt.value
          : this.linkCheckedAt,
      readPosition: data.readPosition.present
          ? data.readPosition.value
          : this.readPosition,
      properties: data.properties.present
          ? data.properties.value
          : this.properties,
      factsText: data.factsText.present ? data.factsText.value : this.factsText,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Item(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('url: $url, ')
          ..write('folderId: $folderId, ')
          ..write('sortState: $sortState, ')
          ..write('sortedBy: $sortedBy, ')
          ..write('aiDescription: $aiDescription, ')
          ..write('transcript: $transcript, ')
          ..write('coverPath: $coverPath, ')
          ..write('previewText: $previewText, ')
          ..write('previewSite: $previewSite, ')
          ..write('previewAuthor: $previewAuthor, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('previewAt: $previewAt, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('placeName: $placeName, ')
          ..write('reminderAt: $reminderAt, ')
          ..write('remindPlace: $remindPlace, ')
          ..write('remindLatitude: $remindLatitude, ')
          ..write('remindLongitude: $remindLongitude, ')
          ..write('remindPlaceName: $remindPlaceName, ')
          ..write('remindPlaceRef: $remindPlaceRef, ')
          ..write('remindPlaceDay: $remindPlaceDay, ')
          ..write('pinnedAt: $pinnedAt, ')
          ..write('document: $document, ')
          ..write('titleAuto: $titleAuto, ')
          ..write('noticeAt: $noticeAt, ')
          ..write('openedAt: $openedAt, ')
          ..write('goneAt: $goneAt, ')
          ..write('goneKept: $goneKept, ')
          ..write('linkCheckedAt: $linkCheckedAt, ')
          ..write('readPosition: $readPosition, ')
          ..write('properties: $properties, ')
          ..write('factsText: $factsText, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    kind,
    title,
    body,
    url,
    folderId,
    sortState,
    sortedBy,
    aiDescription,
    transcript,
    coverPath,
    previewText,
    previewSite,
    previewAuthor,
    durationSeconds,
    previewAt,
    latitude,
    longitude,
    placeName,
    reminderAt,
    remindPlace,
    remindLatitude,
    remindLongitude,
    remindPlaceName,
    remindPlaceRef,
    remindPlaceDay,
    pinnedAt,
    document,
    titleAuto,
    noticeAt,
    openedAt,
    goneAt,
    goneKept,
    linkCheckedAt,
    readPosition,
    properties,
    factsText,
    createdAt,
    updatedAt,
    deletedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Item &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.title == this.title &&
          other.body == this.body &&
          other.url == this.url &&
          other.folderId == this.folderId &&
          other.sortState == this.sortState &&
          other.sortedBy == this.sortedBy &&
          other.aiDescription == this.aiDescription &&
          other.transcript == this.transcript &&
          other.coverPath == this.coverPath &&
          other.previewText == this.previewText &&
          other.previewSite == this.previewSite &&
          other.previewAuthor == this.previewAuthor &&
          other.durationSeconds == this.durationSeconds &&
          other.previewAt == this.previewAt &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.placeName == this.placeName &&
          other.reminderAt == this.reminderAt &&
          other.remindPlace == this.remindPlace &&
          other.remindLatitude == this.remindLatitude &&
          other.remindLongitude == this.remindLongitude &&
          other.remindPlaceName == this.remindPlaceName &&
          other.remindPlaceRef == this.remindPlaceRef &&
          other.remindPlaceDay == this.remindPlaceDay &&
          other.pinnedAt == this.pinnedAt &&
          other.document == this.document &&
          other.titleAuto == this.titleAuto &&
          other.noticeAt == this.noticeAt &&
          other.openedAt == this.openedAt &&
          other.goneAt == this.goneAt &&
          other.goneKept == this.goneKept &&
          other.linkCheckedAt == this.linkCheckedAt &&
          other.readPosition == this.readPosition &&
          other.properties == this.properties &&
          other.factsText == this.factsText &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class ItemsCompanion extends UpdateCompanion<Item> {
  final Value<String> id;
  final Value<ItemKind> kind;
  final Value<String> title;
  final Value<String> body;
  final Value<String?> url;
  final Value<String?> folderId;
  final Value<SortState> sortState;
  final Value<SortedBy> sortedBy;
  final Value<String?> aiDescription;
  final Value<String?> transcript;
  final Value<String?> coverPath;
  final Value<String?> previewText;
  final Value<String?> previewSite;
  final Value<String?> previewAuthor;
  final Value<int?> durationSeconds;
  final Value<DateTime?> previewAt;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<String?> placeName;
  final Value<DateTime?> reminderAt;
  final Value<PlaceReminderKind?> remindPlace;
  final Value<double?> remindLatitude;
  final Value<double?> remindLongitude;
  final Value<String?> remindPlaceName;
  final Value<String?> remindPlaceRef;
  final Value<DateTime?> remindPlaceDay;
  final Value<DateTime?> pinnedAt;
  final Value<String?> document;
  final Value<bool> titleAuto;
  final Value<DateTime?> noticeAt;
  final Value<DateTime?> openedAt;
  final Value<DateTime?> goneAt;
  final Value<bool> goneKept;
  final Value<DateTime?> linkCheckedAt;
  final Value<double?> readPosition;
  final Value<String?> properties;
  final Value<String> factsText;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const ItemsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.url = const Value.absent(),
    this.folderId = const Value.absent(),
    this.sortState = const Value.absent(),
    this.sortedBy = const Value.absent(),
    this.aiDescription = const Value.absent(),
    this.transcript = const Value.absent(),
    this.coverPath = const Value.absent(),
    this.previewText = const Value.absent(),
    this.previewSite = const Value.absent(),
    this.previewAuthor = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.previewAt = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.placeName = const Value.absent(),
    this.reminderAt = const Value.absent(),
    this.remindPlace = const Value.absent(),
    this.remindLatitude = const Value.absent(),
    this.remindLongitude = const Value.absent(),
    this.remindPlaceName = const Value.absent(),
    this.remindPlaceRef = const Value.absent(),
    this.remindPlaceDay = const Value.absent(),
    this.pinnedAt = const Value.absent(),
    this.document = const Value.absent(),
    this.titleAuto = const Value.absent(),
    this.noticeAt = const Value.absent(),
    this.openedAt = const Value.absent(),
    this.goneAt = const Value.absent(),
    this.goneKept = const Value.absent(),
    this.linkCheckedAt = const Value.absent(),
    this.readPosition = const Value.absent(),
    this.properties = const Value.absent(),
    this.factsText = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItemsCompanion.insert({
    required String id,
    required ItemKind kind,
    required String title,
    this.body = const Value.absent(),
    this.url = const Value.absent(),
    this.folderId = const Value.absent(),
    this.sortState = const Value.absent(),
    this.sortedBy = const Value.absent(),
    this.aiDescription = const Value.absent(),
    this.transcript = const Value.absent(),
    this.coverPath = const Value.absent(),
    this.previewText = const Value.absent(),
    this.previewSite = const Value.absent(),
    this.previewAuthor = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.previewAt = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.placeName = const Value.absent(),
    this.reminderAt = const Value.absent(),
    this.remindPlace = const Value.absent(),
    this.remindLatitude = const Value.absent(),
    this.remindLongitude = const Value.absent(),
    this.remindPlaceName = const Value.absent(),
    this.remindPlaceRef = const Value.absent(),
    this.remindPlaceDay = const Value.absent(),
    this.pinnedAt = const Value.absent(),
    this.document = const Value.absent(),
    this.titleAuto = const Value.absent(),
    this.noticeAt = const Value.absent(),
    this.openedAt = const Value.absent(),
    this.goneAt = const Value.absent(),
    this.goneKept = const Value.absent(),
    this.linkCheckedAt = const Value.absent(),
    this.readPosition = const Value.absent(),
    this.properties = const Value.absent(),
    this.factsText = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       title = Value(title),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Item> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? url,
    Expression<String>? folderId,
    Expression<String>? sortState,
    Expression<String>? sortedBy,
    Expression<String>? aiDescription,
    Expression<String>? transcript,
    Expression<String>? coverPath,
    Expression<String>? previewText,
    Expression<String>? previewSite,
    Expression<String>? previewAuthor,
    Expression<int>? durationSeconds,
    Expression<DateTime>? previewAt,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<String>? placeName,
    Expression<DateTime>? reminderAt,
    Expression<String>? remindPlace,
    Expression<double>? remindLatitude,
    Expression<double>? remindLongitude,
    Expression<String>? remindPlaceName,
    Expression<String>? remindPlaceRef,
    Expression<DateTime>? remindPlaceDay,
    Expression<DateTime>? pinnedAt,
    Expression<String>? document,
    Expression<bool>? titleAuto,
    Expression<DateTime>? noticeAt,
    Expression<DateTime>? openedAt,
    Expression<DateTime>? goneAt,
    Expression<bool>? goneKept,
    Expression<DateTime>? linkCheckedAt,
    Expression<double>? readPosition,
    Expression<String>? properties,
    Expression<String>? factsText,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (url != null) 'url': url,
      if (folderId != null) 'folder_id': folderId,
      if (sortState != null) 'sort_state': sortState,
      if (sortedBy != null) 'sorted_by': sortedBy,
      if (aiDescription != null) 'ai_description': aiDescription,
      if (transcript != null) 'transcript': transcript,
      if (coverPath != null) 'cover_path': coverPath,
      if (previewText != null) 'preview_text': previewText,
      if (previewSite != null) 'preview_site': previewSite,
      if (previewAuthor != null) 'preview_author': previewAuthor,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (previewAt != null) 'preview_at': previewAt,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (placeName != null) 'place_name': placeName,
      if (reminderAt != null) 'reminder_at': reminderAt,
      if (remindPlace != null) 'remind_place': remindPlace,
      if (remindLatitude != null) 'remind_latitude': remindLatitude,
      if (remindLongitude != null) 'remind_longitude': remindLongitude,
      if (remindPlaceName != null) 'remind_place_name': remindPlaceName,
      if (remindPlaceRef != null) 'remind_place_ref': remindPlaceRef,
      if (remindPlaceDay != null) 'remind_place_day': remindPlaceDay,
      if (pinnedAt != null) 'pinned_at': pinnedAt,
      if (document != null) 'document': document,
      if (titleAuto != null) 'title_auto': titleAuto,
      if (noticeAt != null) 'notice_at': noticeAt,
      if (openedAt != null) 'opened_at': openedAt,
      if (goneAt != null) 'gone_at': goneAt,
      if (goneKept != null) 'gone_kept': goneKept,
      if (linkCheckedAt != null) 'link_checked_at': linkCheckedAt,
      if (readPosition != null) 'read_position': readPosition,
      if (properties != null) 'properties': properties,
      if (factsText != null) 'facts_text': factsText,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItemsCompanion copyWith({
    Value<String>? id,
    Value<ItemKind>? kind,
    Value<String>? title,
    Value<String>? body,
    Value<String?>? url,
    Value<String?>? folderId,
    Value<SortState>? sortState,
    Value<SortedBy>? sortedBy,
    Value<String?>? aiDescription,
    Value<String?>? transcript,
    Value<String?>? coverPath,
    Value<String?>? previewText,
    Value<String?>? previewSite,
    Value<String?>? previewAuthor,
    Value<int?>? durationSeconds,
    Value<DateTime?>? previewAt,
    Value<double?>? latitude,
    Value<double?>? longitude,
    Value<String?>? placeName,
    Value<DateTime?>? reminderAt,
    Value<PlaceReminderKind?>? remindPlace,
    Value<double?>? remindLatitude,
    Value<double?>? remindLongitude,
    Value<String?>? remindPlaceName,
    Value<String?>? remindPlaceRef,
    Value<DateTime?>? remindPlaceDay,
    Value<DateTime?>? pinnedAt,
    Value<String?>? document,
    Value<bool>? titleAuto,
    Value<DateTime?>? noticeAt,
    Value<DateTime?>? openedAt,
    Value<DateTime?>? goneAt,
    Value<bool>? goneKept,
    Value<DateTime?>? linkCheckedAt,
    Value<double?>? readPosition,
    Value<String?>? properties,
    Value<String>? factsText,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return ItemsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      body: body ?? this.body,
      url: url ?? this.url,
      folderId: folderId ?? this.folderId,
      sortState: sortState ?? this.sortState,
      sortedBy: sortedBy ?? this.sortedBy,
      aiDescription: aiDescription ?? this.aiDescription,
      transcript: transcript ?? this.transcript,
      coverPath: coverPath ?? this.coverPath,
      previewText: previewText ?? this.previewText,
      previewSite: previewSite ?? this.previewSite,
      previewAuthor: previewAuthor ?? this.previewAuthor,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      previewAt: previewAt ?? this.previewAt,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      placeName: placeName ?? this.placeName,
      reminderAt: reminderAt ?? this.reminderAt,
      remindPlace: remindPlace ?? this.remindPlace,
      remindLatitude: remindLatitude ?? this.remindLatitude,
      remindLongitude: remindLongitude ?? this.remindLongitude,
      remindPlaceName: remindPlaceName ?? this.remindPlaceName,
      remindPlaceRef: remindPlaceRef ?? this.remindPlaceRef,
      remindPlaceDay: remindPlaceDay ?? this.remindPlaceDay,
      pinnedAt: pinnedAt ?? this.pinnedAt,
      document: document ?? this.document,
      titleAuto: titleAuto ?? this.titleAuto,
      noticeAt: noticeAt ?? this.noticeAt,
      openedAt: openedAt ?? this.openedAt,
      goneAt: goneAt ?? this.goneAt,
      goneKept: goneKept ?? this.goneKept,
      linkCheckedAt: linkCheckedAt ?? this.linkCheckedAt,
      readPosition: readPosition ?? this.readPosition,
      properties: properties ?? this.properties,
      factsText: factsText ?? this.factsText,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $ItemsTable.$converterkind.toSql(kind.value),
      );
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (folderId.present) {
      map['folder_id'] = Variable<String>(folderId.value);
    }
    if (sortState.present) {
      map['sort_state'] = Variable<String>(
        $ItemsTable.$convertersortState.toSql(sortState.value),
      );
    }
    if (sortedBy.present) {
      map['sorted_by'] = Variable<String>(
        $ItemsTable.$convertersortedBy.toSql(sortedBy.value),
      );
    }
    if (aiDescription.present) {
      map['ai_description'] = Variable<String>(aiDescription.value);
    }
    if (transcript.present) {
      map['transcript'] = Variable<String>(transcript.value);
    }
    if (coverPath.present) {
      map['cover_path'] = Variable<String>(coverPath.value);
    }
    if (previewText.present) {
      map['preview_text'] = Variable<String>(previewText.value);
    }
    if (previewSite.present) {
      map['preview_site'] = Variable<String>(previewSite.value);
    }
    if (previewAuthor.present) {
      map['preview_author'] = Variable<String>(previewAuthor.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (previewAt.present) {
      map['preview_at'] = Variable<DateTime>(previewAt.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (placeName.present) {
      map['place_name'] = Variable<String>(placeName.value);
    }
    if (reminderAt.present) {
      map['reminder_at'] = Variable<DateTime>(reminderAt.value);
    }
    if (remindPlace.present) {
      map['remind_place'] = Variable<String>(
        $ItemsTable.$converterremindPlacen.toSql(remindPlace.value),
      );
    }
    if (remindLatitude.present) {
      map['remind_latitude'] = Variable<double>(remindLatitude.value);
    }
    if (remindLongitude.present) {
      map['remind_longitude'] = Variable<double>(remindLongitude.value);
    }
    if (remindPlaceName.present) {
      map['remind_place_name'] = Variable<String>(remindPlaceName.value);
    }
    if (remindPlaceRef.present) {
      map['remind_place_ref'] = Variable<String>(remindPlaceRef.value);
    }
    if (remindPlaceDay.present) {
      map['remind_place_day'] = Variable<DateTime>(remindPlaceDay.value);
    }
    if (pinnedAt.present) {
      map['pinned_at'] = Variable<DateTime>(pinnedAt.value);
    }
    if (document.present) {
      map['document'] = Variable<String>(document.value);
    }
    if (titleAuto.present) {
      map['title_auto'] = Variable<bool>(titleAuto.value);
    }
    if (noticeAt.present) {
      map['notice_at'] = Variable<DateTime>(noticeAt.value);
    }
    if (openedAt.present) {
      map['opened_at'] = Variable<DateTime>(openedAt.value);
    }
    if (goneAt.present) {
      map['gone_at'] = Variable<DateTime>(goneAt.value);
    }
    if (goneKept.present) {
      map['gone_kept'] = Variable<bool>(goneKept.value);
    }
    if (linkCheckedAt.present) {
      map['link_checked_at'] = Variable<DateTime>(linkCheckedAt.value);
    }
    if (readPosition.present) {
      map['read_position'] = Variable<double>(readPosition.value);
    }
    if (properties.present) {
      map['properties'] = Variable<String>(properties.value);
    }
    if (factsText.present) {
      map['facts_text'] = Variable<String>(factsText.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('url: $url, ')
          ..write('folderId: $folderId, ')
          ..write('sortState: $sortState, ')
          ..write('sortedBy: $sortedBy, ')
          ..write('aiDescription: $aiDescription, ')
          ..write('transcript: $transcript, ')
          ..write('coverPath: $coverPath, ')
          ..write('previewText: $previewText, ')
          ..write('previewSite: $previewSite, ')
          ..write('previewAuthor: $previewAuthor, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('previewAt: $previewAt, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('placeName: $placeName, ')
          ..write('reminderAt: $reminderAt, ')
          ..write('remindPlace: $remindPlace, ')
          ..write('remindLatitude: $remindLatitude, ')
          ..write('remindLongitude: $remindLongitude, ')
          ..write('remindPlaceName: $remindPlaceName, ')
          ..write('remindPlaceRef: $remindPlaceRef, ')
          ..write('remindPlaceDay: $remindPlaceDay, ')
          ..write('pinnedAt: $pinnedAt, ')
          ..write('document: $document, ')
          ..write('titleAuto: $titleAuto, ')
          ..write('noticeAt: $noticeAt, ')
          ..write('openedAt: $openedAt, ')
          ..write('goneAt: $goneAt, ')
          ..write('goneKept: $goneKept, ')
          ..write('linkCheckedAt: $linkCheckedAt, ')
          ..write('readPosition: $readPosition, ')
          ..write('properties: $properties, ')
          ..write('factsText: $factsText, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttachmentsTable extends Attachments
    with TableInfo<$AttachmentsTable, Attachment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttachmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeMeta = const VerificationMeta('mime');
  @override
  late final GeneratedColumn<String> mime = GeneratedColumn<String>(
    'mime',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeMeta = const VerificationMeta('size');
  @override
  late final GeneratedColumn<int> size = GeneratedColumn<int>(
    'size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thumbPathMeta = const VerificationMeta(
    'thumbPath',
  );
  @override
  late final GeneratedColumn<String> thumbPath = GeneratedColumn<String>(
    'thumb_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    itemId,
    path,
    mime,
    size,
    width,
    height,
    thumbPath,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attachments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Attachment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('mime')) {
      context.handle(
        _mimeMeta,
        mime.isAcceptableOrUnknown(data['mime']!, _mimeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeMeta);
    }
    if (data.containsKey('size')) {
      context.handle(
        _sizeMeta,
        size.isAcceptableOrUnknown(data['size']!, _sizeMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeMeta);
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    }
    if (data.containsKey('thumb_path')) {
      context.handle(
        _thumbPathMeta,
        thumbPath.isAcceptableOrUnknown(data['thumb_path']!, _thumbPathMeta),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Attachment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Attachment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      mime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime'],
      )!,
      size: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      ),
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      ),
      thumbPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumb_path'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $AttachmentsTable createAlias(String alias) {
    return $AttachmentsTable(attachedDatabase, alias);
  }
}

class Attachment extends DataClass implements Insertable<Attachment> {
  final String id;
  final String itemId;

  /// Путь от папки приложения: абсолютный протухает после переустановки.
  final String path;
  final String mime;
  final int size;
  final int? width;
  final int? height;
  final String? thumbPath;
  final int position;
  const Attachment({
    required this.id,
    required this.itemId,
    required this.path,
    required this.mime,
    required this.size,
    this.width,
    this.height,
    this.thumbPath,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['item_id'] = Variable<String>(itemId);
    map['path'] = Variable<String>(path);
    map['mime'] = Variable<String>(mime);
    map['size'] = Variable<int>(size);
    if (!nullToAbsent || width != null) {
      map['width'] = Variable<int>(width);
    }
    if (!nullToAbsent || height != null) {
      map['height'] = Variable<int>(height);
    }
    if (!nullToAbsent || thumbPath != null) {
      map['thumb_path'] = Variable<String>(thumbPath);
    }
    map['position'] = Variable<int>(position);
    return map;
  }

  AttachmentsCompanion toCompanion(bool nullToAbsent) {
    return AttachmentsCompanion(
      id: Value(id),
      itemId: Value(itemId),
      path: Value(path),
      mime: Value(mime),
      size: Value(size),
      width: width == null && nullToAbsent
          ? const Value.absent()
          : Value(width),
      height: height == null && nullToAbsent
          ? const Value.absent()
          : Value(height),
      thumbPath: thumbPath == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbPath),
      position: Value(position),
    );
  }

  factory Attachment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Attachment(
      id: serializer.fromJson<String>(json['id']),
      itemId: serializer.fromJson<String>(json['itemId']),
      path: serializer.fromJson<String>(json['path']),
      mime: serializer.fromJson<String>(json['mime']),
      size: serializer.fromJson<int>(json['size']),
      width: serializer.fromJson<int?>(json['width']),
      height: serializer.fromJson<int?>(json['height']),
      thumbPath: serializer.fromJson<String?>(json['thumbPath']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'itemId': serializer.toJson<String>(itemId),
      'path': serializer.toJson<String>(path),
      'mime': serializer.toJson<String>(mime),
      'size': serializer.toJson<int>(size),
      'width': serializer.toJson<int?>(width),
      'height': serializer.toJson<int?>(height),
      'thumbPath': serializer.toJson<String?>(thumbPath),
      'position': serializer.toJson<int>(position),
    };
  }

  Attachment copyWith({
    String? id,
    String? itemId,
    String? path,
    String? mime,
    int? size,
    Value<int?> width = const Value.absent(),
    Value<int?> height = const Value.absent(),
    Value<String?> thumbPath = const Value.absent(),
    int? position,
  }) => Attachment(
    id: id ?? this.id,
    itemId: itemId ?? this.itemId,
    path: path ?? this.path,
    mime: mime ?? this.mime,
    size: size ?? this.size,
    width: width.present ? width.value : this.width,
    height: height.present ? height.value : this.height,
    thumbPath: thumbPath.present ? thumbPath.value : this.thumbPath,
    position: position ?? this.position,
  );
  Attachment copyWithCompanion(AttachmentsCompanion data) {
    return Attachment(
      id: data.id.present ? data.id.value : this.id,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      path: data.path.present ? data.path.value : this.path,
      mime: data.mime.present ? data.mime.value : this.mime,
      size: data.size.present ? data.size.value : this.size,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      thumbPath: data.thumbPath.present ? data.thumbPath.value : this.thumbPath,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Attachment(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('path: $path, ')
          ..write('mime: $mime, ')
          ..write('size: $size, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('thumbPath: $thumbPath, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    itemId,
    path,
    mime,
    size,
    width,
    height,
    thumbPath,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Attachment &&
          other.id == this.id &&
          other.itemId == this.itemId &&
          other.path == this.path &&
          other.mime == this.mime &&
          other.size == this.size &&
          other.width == this.width &&
          other.height == this.height &&
          other.thumbPath == this.thumbPath &&
          other.position == this.position);
}

class AttachmentsCompanion extends UpdateCompanion<Attachment> {
  final Value<String> id;
  final Value<String> itemId;
  final Value<String> path;
  final Value<String> mime;
  final Value<int> size;
  final Value<int?> width;
  final Value<int?> height;
  final Value<String?> thumbPath;
  final Value<int> position;
  final Value<int> rowid;
  const AttachmentsCompanion({
    this.id = const Value.absent(),
    this.itemId = const Value.absent(),
    this.path = const Value.absent(),
    this.mime = const Value.absent(),
    this.size = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.thumbPath = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttachmentsCompanion.insert({
    required String id,
    required String itemId,
    required String path,
    required String mime,
    required int size,
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.thumbPath = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       itemId = Value(itemId),
       path = Value(path),
       mime = Value(mime),
       size = Value(size);
  static Insertable<Attachment> custom({
    Expression<String>? id,
    Expression<String>? itemId,
    Expression<String>? path,
    Expression<String>? mime,
    Expression<int>? size,
    Expression<int>? width,
    Expression<int>? height,
    Expression<String>? thumbPath,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemId != null) 'item_id': itemId,
      if (path != null) 'path': path,
      if (mime != null) 'mime': mime,
      if (size != null) 'size': size,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (thumbPath != null) 'thumb_path': thumbPath,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttachmentsCompanion copyWith({
    Value<String>? id,
    Value<String>? itemId,
    Value<String>? path,
    Value<String>? mime,
    Value<int>? size,
    Value<int?>? width,
    Value<int?>? height,
    Value<String?>? thumbPath,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return AttachmentsCompanion(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      path: path ?? this.path,
      mime: mime ?? this.mime,
      size: size ?? this.size,
      width: width ?? this.width,
      height: height ?? this.height,
      thumbPath: thumbPath ?? this.thumbPath,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (mime.present) {
      map['mime'] = Variable<String>(mime.value);
    }
    if (size.present) {
      map['size'] = Variable<int>(size.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (thumbPath.present) {
      map['thumb_path'] = Variable<String>(thumbPath.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttachmentsCompanion(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('path: $path, ')
          ..write('mime: $mime, ')
          ..write('size: $size, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('thumbPath: $thumbPath, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FileJobsTable extends FileJobs with TableInfo<$FileJobsTable, FileJob> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FileJobsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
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
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<String> target = GeneratedColumn<String>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeMeta = const VerificationMeta('mime');
  @override
  late final GeneratedColumn<String> mime = GeneratedColumn<String>(
    'mime',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeMeta = const VerificationMeta('size');
  @override
  late final GeneratedColumn<int> size = GeneratedColumn<int>(
    'size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _claimedByMeta = const VerificationMeta(
    'claimedBy',
  );
  @override
  late final GeneratedColumn<String> claimedBy = GeneratedColumn<String>(
    'claimed_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _claimedUntilMeta = const VerificationMeta(
    'claimedUntil',
  );
  @override
  late final GeneratedColumn<int> claimedUntil = GeneratedColumn<int>(
    'claimed_until',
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
    itemId,
    position,
    source,
    target,
    mime,
    size,
    attempts,
    claimedBy,
    claimedUntil,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'file_jobs';
  @override
  VerificationContext validateIntegrity(
    Insertable<FileJob> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('mime')) {
      context.handle(
        _mimeMeta,
        mime.isAcceptableOrUnknown(data['mime']!, _mimeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeMeta);
    }
    if (data.containsKey('size')) {
      context.handle(
        _sizeMeta,
        size.isAcceptableOrUnknown(data['size']!, _sizeMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('claimed_by')) {
      context.handle(
        _claimedByMeta,
        claimedBy.isAcceptableOrUnknown(data['claimed_by']!, _claimedByMeta),
      );
    }
    if (data.containsKey('claimed_until')) {
      context.handle(
        _claimedUntilMeta,
        claimedUntil.isAcceptableOrUnknown(
          data['claimed_until']!,
          _claimedUntilMeta,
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
  FileJob map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FileJob(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target'],
      )!,
      mime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime'],
      )!,
      size: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      claimedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}claimed_by'],
      ),
      claimedUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}claimed_until'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $FileJobsTable createAlias(String alias) {
    return $FileJobsTable(attachedDatabase, alias);
  }
}

class FileJob extends DataClass implements Insertable<FileJob> {
  final String id;
  final String itemId;
  final int position;

  /// Откуда брать: полный путь на телефоне.
  final String source;

  /// Куда класть: путь от папки приложения, как у вложения.
  final String target;
  final String mime;
  final int size;
  final int attempts;
  final String? claimedBy;

  /// До какого времени задача занята, миллисекунды от 1970 года.
  final int? claimedUntil;
  final DateTime createdAt;
  const FileJob({
    required this.id,
    required this.itemId,
    required this.position,
    required this.source,
    required this.target,
    required this.mime,
    required this.size,
    required this.attempts,
    this.claimedBy,
    this.claimedUntil,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['item_id'] = Variable<String>(itemId);
    map['position'] = Variable<int>(position);
    map['source'] = Variable<String>(source);
    map['target'] = Variable<String>(target);
    map['mime'] = Variable<String>(mime);
    map['size'] = Variable<int>(size);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || claimedBy != null) {
      map['claimed_by'] = Variable<String>(claimedBy);
    }
    if (!nullToAbsent || claimedUntil != null) {
      map['claimed_until'] = Variable<int>(claimedUntil);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  FileJobsCompanion toCompanion(bool nullToAbsent) {
    return FileJobsCompanion(
      id: Value(id),
      itemId: Value(itemId),
      position: Value(position),
      source: Value(source),
      target: Value(target),
      mime: Value(mime),
      size: Value(size),
      attempts: Value(attempts),
      claimedBy: claimedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(claimedBy),
      claimedUntil: claimedUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(claimedUntil),
      createdAt: Value(createdAt),
    );
  }

  factory FileJob.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FileJob(
      id: serializer.fromJson<String>(json['id']),
      itemId: serializer.fromJson<String>(json['itemId']),
      position: serializer.fromJson<int>(json['position']),
      source: serializer.fromJson<String>(json['source']),
      target: serializer.fromJson<String>(json['target']),
      mime: serializer.fromJson<String>(json['mime']),
      size: serializer.fromJson<int>(json['size']),
      attempts: serializer.fromJson<int>(json['attempts']),
      claimedBy: serializer.fromJson<String?>(json['claimedBy']),
      claimedUntil: serializer.fromJson<int?>(json['claimedUntil']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'itemId': serializer.toJson<String>(itemId),
      'position': serializer.toJson<int>(position),
      'source': serializer.toJson<String>(source),
      'target': serializer.toJson<String>(target),
      'mime': serializer.toJson<String>(mime),
      'size': serializer.toJson<int>(size),
      'attempts': serializer.toJson<int>(attempts),
      'claimedBy': serializer.toJson<String?>(claimedBy),
      'claimedUntil': serializer.toJson<int?>(claimedUntil),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  FileJob copyWith({
    String? id,
    String? itemId,
    int? position,
    String? source,
    String? target,
    String? mime,
    int? size,
    int? attempts,
    Value<String?> claimedBy = const Value.absent(),
    Value<int?> claimedUntil = const Value.absent(),
    DateTime? createdAt,
  }) => FileJob(
    id: id ?? this.id,
    itemId: itemId ?? this.itemId,
    position: position ?? this.position,
    source: source ?? this.source,
    target: target ?? this.target,
    mime: mime ?? this.mime,
    size: size ?? this.size,
    attempts: attempts ?? this.attempts,
    claimedBy: claimedBy.present ? claimedBy.value : this.claimedBy,
    claimedUntil: claimedUntil.present ? claimedUntil.value : this.claimedUntil,
    createdAt: createdAt ?? this.createdAt,
  );
  FileJob copyWithCompanion(FileJobsCompanion data) {
    return FileJob(
      id: data.id.present ? data.id.value : this.id,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      position: data.position.present ? data.position.value : this.position,
      source: data.source.present ? data.source.value : this.source,
      target: data.target.present ? data.target.value : this.target,
      mime: data.mime.present ? data.mime.value : this.mime,
      size: data.size.present ? data.size.value : this.size,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      claimedBy: data.claimedBy.present ? data.claimedBy.value : this.claimedBy,
      claimedUntil: data.claimedUntil.present
          ? data.claimedUntil.value
          : this.claimedUntil,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FileJob(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('position: $position, ')
          ..write('source: $source, ')
          ..write('target: $target, ')
          ..write('mime: $mime, ')
          ..write('size: $size, ')
          ..write('attempts: $attempts, ')
          ..write('claimedBy: $claimedBy, ')
          ..write('claimedUntil: $claimedUntil, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    itemId,
    position,
    source,
    target,
    mime,
    size,
    attempts,
    claimedBy,
    claimedUntil,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FileJob &&
          other.id == this.id &&
          other.itemId == this.itemId &&
          other.position == this.position &&
          other.source == this.source &&
          other.target == this.target &&
          other.mime == this.mime &&
          other.size == this.size &&
          other.attempts == this.attempts &&
          other.claimedBy == this.claimedBy &&
          other.claimedUntil == this.claimedUntil &&
          other.createdAt == this.createdAt);
}

class FileJobsCompanion extends UpdateCompanion<FileJob> {
  final Value<String> id;
  final Value<String> itemId;
  final Value<int> position;
  final Value<String> source;
  final Value<String> target;
  final Value<String> mime;
  final Value<int> size;
  final Value<int> attempts;
  final Value<String?> claimedBy;
  final Value<int?> claimedUntil;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const FileJobsCompanion({
    this.id = const Value.absent(),
    this.itemId = const Value.absent(),
    this.position = const Value.absent(),
    this.source = const Value.absent(),
    this.target = const Value.absent(),
    this.mime = const Value.absent(),
    this.size = const Value.absent(),
    this.attempts = const Value.absent(),
    this.claimedBy = const Value.absent(),
    this.claimedUntil = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FileJobsCompanion.insert({
    required String id,
    required String itemId,
    required int position,
    required String source,
    required String target,
    required String mime,
    required int size,
    this.attempts = const Value.absent(),
    this.claimedBy = const Value.absent(),
    this.claimedUntil = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       itemId = Value(itemId),
       position = Value(position),
       source = Value(source),
       target = Value(target),
       mime = Value(mime),
       size = Value(size),
       createdAt = Value(createdAt);
  static Insertable<FileJob> custom({
    Expression<String>? id,
    Expression<String>? itemId,
    Expression<int>? position,
    Expression<String>? source,
    Expression<String>? target,
    Expression<String>? mime,
    Expression<int>? size,
    Expression<int>? attempts,
    Expression<String>? claimedBy,
    Expression<int>? claimedUntil,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemId != null) 'item_id': itemId,
      if (position != null) 'position': position,
      if (source != null) 'source': source,
      if (target != null) 'target': target,
      if (mime != null) 'mime': mime,
      if (size != null) 'size': size,
      if (attempts != null) 'attempts': attempts,
      if (claimedBy != null) 'claimed_by': claimedBy,
      if (claimedUntil != null) 'claimed_until': claimedUntil,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FileJobsCompanion copyWith({
    Value<String>? id,
    Value<String>? itemId,
    Value<int>? position,
    Value<String>? source,
    Value<String>? target,
    Value<String>? mime,
    Value<int>? size,
    Value<int>? attempts,
    Value<String?>? claimedBy,
    Value<int?>? claimedUntil,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return FileJobsCompanion(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      position: position ?? this.position,
      source: source ?? this.source,
      target: target ?? this.target,
      mime: mime ?? this.mime,
      size: size ?? this.size,
      attempts: attempts ?? this.attempts,
      claimedBy: claimedBy ?? this.claimedBy,
      claimedUntil: claimedUntil ?? this.claimedUntil,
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
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (target.present) {
      map['target'] = Variable<String>(target.value);
    }
    if (mime.present) {
      map['mime'] = Variable<String>(mime.value);
    }
    if (size.present) {
      map['size'] = Variable<int>(size.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (claimedBy.present) {
      map['claimed_by'] = Variable<String>(claimedBy.value);
    }
    if (claimedUntil.present) {
      map['claimed_until'] = Variable<int>(claimedUntil.value);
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
    return (StringBuffer('FileJobsCompanion(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('position: $position, ')
          ..write('source: $source, ')
          ..write('target: $target, ')
          ..write('mime: $mime, ')
          ..write('size: $size, ')
          ..write('attempts: $attempts, ')
          ..write('claimedBy: $claimedBy, ')
          ..write('claimedUntil: $claimedUntil, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FactsTable extends Facts with TableInfo<$FactsTable, Fact> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FactsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _extractorMeta = const VerificationMeta(
    'extractor',
  );
  @override
  late final GeneratedColumn<String> extractor = GeneratedColumn<String>(
    'extractor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<FactKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<FactKind>($FactsTable.$converterkind);
  static const VerificationMeta _detailMeta = const VerificationMeta('detail');
  @override
  late final GeneratedColumn<String> detail = GeneratedColumn<String>(
    'detail',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<double> number = GeneratedColumn<double>(
    'number',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    itemId,
    extractor,
    kind,
    detail,
    value,
    number,
    at,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'facts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Fact> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('extractor')) {
      context.handle(
        _extractorMeta,
        extractor.isAcceptableOrUnknown(data['extractor']!, _extractorMeta),
      );
    } else if (isInserting) {
      context.missing(_extractorMeta);
    }
    if (data.containsKey('detail')) {
      context.handle(
        _detailMeta,
        detail.isAcceptableOrUnknown(data['detail']!, _detailMeta),
      );
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Fact map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Fact(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      extractor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extractor'],
      )!,
      kind: $FactsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      detail: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detail'],
      ),
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}number'],
      ),
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $FactsTable createAlias(String alias) {
    return $FactsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<FactKind, String, String> $converterkind =
      const EnumNameConverter<FactKind>(FactKind.values);
}

class Fact extends DataClass implements Insertable<Fact> {
  final String id;
  final String itemId;
  final String extractor;
  final FactKind kind;

  /// Уточнение: валюта, номер для набора, лист или слайд документа, долгота места.
  final String? detail;

  /// Как показать и искать: «35 лей», «+373 69 123 456», текст листа.
  final String value;

  /// Число для фильтров: сумма, широта места.
  final double? number;
  final DateTime? at;
  final int position;
  const Fact({
    required this.id,
    required this.itemId,
    required this.extractor,
    required this.kind,
    this.detail,
    required this.value,
    this.number,
    this.at,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['item_id'] = Variable<String>(itemId);
    map['extractor'] = Variable<String>(extractor);
    {
      map['kind'] = Variable<String>($FactsTable.$converterkind.toSql(kind));
    }
    if (!nullToAbsent || detail != null) {
      map['detail'] = Variable<String>(detail);
    }
    map['value'] = Variable<String>(value);
    if (!nullToAbsent || number != null) {
      map['number'] = Variable<double>(number);
    }
    if (!nullToAbsent || at != null) {
      map['at'] = Variable<DateTime>(at);
    }
    map['position'] = Variable<int>(position);
    return map;
  }

  FactsCompanion toCompanion(bool nullToAbsent) {
    return FactsCompanion(
      id: Value(id),
      itemId: Value(itemId),
      extractor: Value(extractor),
      kind: Value(kind),
      detail: detail == null && nullToAbsent
          ? const Value.absent()
          : Value(detail),
      value: Value(value),
      number: number == null && nullToAbsent
          ? const Value.absent()
          : Value(number),
      at: at == null && nullToAbsent ? const Value.absent() : Value(at),
      position: Value(position),
    );
  }

  factory Fact.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Fact(
      id: serializer.fromJson<String>(json['id']),
      itemId: serializer.fromJson<String>(json['itemId']),
      extractor: serializer.fromJson<String>(json['extractor']),
      kind: $FactsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      detail: serializer.fromJson<String?>(json['detail']),
      value: serializer.fromJson<String>(json['value']),
      number: serializer.fromJson<double?>(json['number']),
      at: serializer.fromJson<DateTime?>(json['at']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'itemId': serializer.toJson<String>(itemId),
      'extractor': serializer.toJson<String>(extractor),
      'kind': serializer.toJson<String>(
        $FactsTable.$converterkind.toJson(kind),
      ),
      'detail': serializer.toJson<String?>(detail),
      'value': serializer.toJson<String>(value),
      'number': serializer.toJson<double?>(number),
      'at': serializer.toJson<DateTime?>(at),
      'position': serializer.toJson<int>(position),
    };
  }

  Fact copyWith({
    String? id,
    String? itemId,
    String? extractor,
    FactKind? kind,
    Value<String?> detail = const Value.absent(),
    String? value,
    Value<double?> number = const Value.absent(),
    Value<DateTime?> at = const Value.absent(),
    int? position,
  }) => Fact(
    id: id ?? this.id,
    itemId: itemId ?? this.itemId,
    extractor: extractor ?? this.extractor,
    kind: kind ?? this.kind,
    detail: detail.present ? detail.value : this.detail,
    value: value ?? this.value,
    number: number.present ? number.value : this.number,
    at: at.present ? at.value : this.at,
    position: position ?? this.position,
  );
  Fact copyWithCompanion(FactsCompanion data) {
    return Fact(
      id: data.id.present ? data.id.value : this.id,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      extractor: data.extractor.present ? data.extractor.value : this.extractor,
      kind: data.kind.present ? data.kind.value : this.kind,
      detail: data.detail.present ? data.detail.value : this.detail,
      value: data.value.present ? data.value.value : this.value,
      number: data.number.present ? data.number.value : this.number,
      at: data.at.present ? data.at.value : this.at,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Fact(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('extractor: $extractor, ')
          ..write('kind: $kind, ')
          ..write('detail: $detail, ')
          ..write('value: $value, ')
          ..write('number: $number, ')
          ..write('at: $at, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    itemId,
    extractor,
    kind,
    detail,
    value,
    number,
    at,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Fact &&
          other.id == this.id &&
          other.itemId == this.itemId &&
          other.extractor == this.extractor &&
          other.kind == this.kind &&
          other.detail == this.detail &&
          other.value == this.value &&
          other.number == this.number &&
          other.at == this.at &&
          other.position == this.position);
}

class FactsCompanion extends UpdateCompanion<Fact> {
  final Value<String> id;
  final Value<String> itemId;
  final Value<String> extractor;
  final Value<FactKind> kind;
  final Value<String?> detail;
  final Value<String> value;
  final Value<double?> number;
  final Value<DateTime?> at;
  final Value<int> position;
  final Value<int> rowid;
  const FactsCompanion({
    this.id = const Value.absent(),
    this.itemId = const Value.absent(),
    this.extractor = const Value.absent(),
    this.kind = const Value.absent(),
    this.detail = const Value.absent(),
    this.value = const Value.absent(),
    this.number = const Value.absent(),
    this.at = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FactsCompanion.insert({
    required String id,
    required String itemId,
    required String extractor,
    required FactKind kind,
    this.detail = const Value.absent(),
    required String value,
    this.number = const Value.absent(),
    this.at = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       itemId = Value(itemId),
       extractor = Value(extractor),
       kind = Value(kind),
       value = Value(value);
  static Insertable<Fact> custom({
    Expression<String>? id,
    Expression<String>? itemId,
    Expression<String>? extractor,
    Expression<String>? kind,
    Expression<String>? detail,
    Expression<String>? value,
    Expression<double>? number,
    Expression<DateTime>? at,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemId != null) 'item_id': itemId,
      if (extractor != null) 'extractor': extractor,
      if (kind != null) 'kind': kind,
      if (detail != null) 'detail': detail,
      if (value != null) 'value': value,
      if (number != null) 'number': number,
      if (at != null) 'at': at,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FactsCompanion copyWith({
    Value<String>? id,
    Value<String>? itemId,
    Value<String>? extractor,
    Value<FactKind>? kind,
    Value<String?>? detail,
    Value<String>? value,
    Value<double?>? number,
    Value<DateTime?>? at,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return FactsCompanion(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      extractor: extractor ?? this.extractor,
      kind: kind ?? this.kind,
      detail: detail ?? this.detail,
      value: value ?? this.value,
      number: number ?? this.number,
      at: at ?? this.at,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (extractor.present) {
      map['extractor'] = Variable<String>(extractor.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $FactsTable.$converterkind.toSql(kind.value),
      );
    }
    if (detail.present) {
      map['detail'] = Variable<String>(detail.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (number.present) {
      map['number'] = Variable<double>(number.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FactsCompanion(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('extractor: $extractor, ')
          ..write('kind: $kind, ')
          ..write('detail: $detail, ')
          ..write('value: $value, ')
          ..write('number: $number, ')
          ..write('at: $at, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExtractorRunsTable extends ExtractorRuns
    with TableInfo<$ExtractorRunsTable, ExtractorRun> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExtractorRunsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _extractorMeta = const VerificationMeta(
    'extractor',
  );
  @override
  late final GeneratedColumn<String> extractor = GeneratedColumn<String>(
    'extractor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemStampMeta = const VerificationMeta(
    'itemStamp',
  );
  @override
  late final GeneratedColumn<String> itemStamp = GeneratedColumn<String>(
    'item_stamp',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextTryMeta = const VerificationMeta(
    'nextTry',
  );
  @override
  late final GeneratedColumn<int> nextTry = GeneratedColumn<int>(
    'next_try',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _errorMeta = const VerificationMeta('error');
  @override
  late final GeneratedColumn<String> error = GeneratedColumn<String>(
    'error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    itemId,
    extractor,
    version,
    itemStamp,
    attempts,
    nextTry,
    error,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'extractor_runs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExtractorRun> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('extractor')) {
      context.handle(
        _extractorMeta,
        extractor.isAcceptableOrUnknown(data['extractor']!, _extractorMeta),
      );
    } else if (isInserting) {
      context.missing(_extractorMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('item_stamp')) {
      context.handle(
        _itemStampMeta,
        itemStamp.isAcceptableOrUnknown(data['item_stamp']!, _itemStampMeta),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('next_try')) {
      context.handle(
        _nextTryMeta,
        nextTry.isAcceptableOrUnknown(data['next_try']!, _nextTryMeta),
      );
    }
    if (data.containsKey('error')) {
      context.handle(
        _errorMeta,
        error.isAcceptableOrUnknown(data['error']!, _errorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemId, extractor};
  @override
  ExtractorRun map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExtractorRun(
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      extractor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extractor'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      itemStamp: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_stamp'],
      ),
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      nextTry: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}next_try'],
      ),
      error: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error'],
      ),
    );
  }

  @override
  $ExtractorRunsTable createAlias(String alias) {
    return $ExtractorRunsTable(attachedDatabase, alias);
  }
}

class ExtractorRun extends DataClass implements Insertable<ExtractorRun> {
  final String itemId;
  final String extractor;
  final int version;

  /// Отпечаток того, от чего зависят факты: правка, набор вложений, превью.
  final String? itemStamp;
  final int attempts;

  /// Сетевому: когда пробовать снова, миллисекунды от 1970 года.
  final int? nextTry;
  final String? error;
  const ExtractorRun({
    required this.itemId,
    required this.extractor,
    required this.version,
    this.itemStamp,
    required this.attempts,
    this.nextTry,
    this.error,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_id'] = Variable<String>(itemId);
    map['extractor'] = Variable<String>(extractor);
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || itemStamp != null) {
      map['item_stamp'] = Variable<String>(itemStamp);
    }
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || nextTry != null) {
      map['next_try'] = Variable<int>(nextTry);
    }
    if (!nullToAbsent || error != null) {
      map['error'] = Variable<String>(error);
    }
    return map;
  }

  ExtractorRunsCompanion toCompanion(bool nullToAbsent) {
    return ExtractorRunsCompanion(
      itemId: Value(itemId),
      extractor: Value(extractor),
      version: Value(version),
      itemStamp: itemStamp == null && nullToAbsent
          ? const Value.absent()
          : Value(itemStamp),
      attempts: Value(attempts),
      nextTry: nextTry == null && nullToAbsent
          ? const Value.absent()
          : Value(nextTry),
      error: error == null && nullToAbsent
          ? const Value.absent()
          : Value(error),
    );
  }

  factory ExtractorRun.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExtractorRun(
      itemId: serializer.fromJson<String>(json['itemId']),
      extractor: serializer.fromJson<String>(json['extractor']),
      version: serializer.fromJson<int>(json['version']),
      itemStamp: serializer.fromJson<String?>(json['itemStamp']),
      attempts: serializer.fromJson<int>(json['attempts']),
      nextTry: serializer.fromJson<int?>(json['nextTry']),
      error: serializer.fromJson<String?>(json['error']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemId': serializer.toJson<String>(itemId),
      'extractor': serializer.toJson<String>(extractor),
      'version': serializer.toJson<int>(version),
      'itemStamp': serializer.toJson<String?>(itemStamp),
      'attempts': serializer.toJson<int>(attempts),
      'nextTry': serializer.toJson<int?>(nextTry),
      'error': serializer.toJson<String?>(error),
    };
  }

  ExtractorRun copyWith({
    String? itemId,
    String? extractor,
    int? version,
    Value<String?> itemStamp = const Value.absent(),
    int? attempts,
    Value<int?> nextTry = const Value.absent(),
    Value<String?> error = const Value.absent(),
  }) => ExtractorRun(
    itemId: itemId ?? this.itemId,
    extractor: extractor ?? this.extractor,
    version: version ?? this.version,
    itemStamp: itemStamp.present ? itemStamp.value : this.itemStamp,
    attempts: attempts ?? this.attempts,
    nextTry: nextTry.present ? nextTry.value : this.nextTry,
    error: error.present ? error.value : this.error,
  );
  ExtractorRun copyWithCompanion(ExtractorRunsCompanion data) {
    return ExtractorRun(
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      extractor: data.extractor.present ? data.extractor.value : this.extractor,
      version: data.version.present ? data.version.value : this.version,
      itemStamp: data.itemStamp.present ? data.itemStamp.value : this.itemStamp,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      nextTry: data.nextTry.present ? data.nextTry.value : this.nextTry,
      error: data.error.present ? data.error.value : this.error,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExtractorRun(')
          ..write('itemId: $itemId, ')
          ..write('extractor: $extractor, ')
          ..write('version: $version, ')
          ..write('itemStamp: $itemStamp, ')
          ..write('attempts: $attempts, ')
          ..write('nextTry: $nextTry, ')
          ..write('error: $error')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    itemId,
    extractor,
    version,
    itemStamp,
    attempts,
    nextTry,
    error,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExtractorRun &&
          other.itemId == this.itemId &&
          other.extractor == this.extractor &&
          other.version == this.version &&
          other.itemStamp == this.itemStamp &&
          other.attempts == this.attempts &&
          other.nextTry == this.nextTry &&
          other.error == this.error);
}

class ExtractorRunsCompanion extends UpdateCompanion<ExtractorRun> {
  final Value<String> itemId;
  final Value<String> extractor;
  final Value<int> version;
  final Value<String?> itemStamp;
  final Value<int> attempts;
  final Value<int?> nextTry;
  final Value<String?> error;
  final Value<int> rowid;
  const ExtractorRunsCompanion({
    this.itemId = const Value.absent(),
    this.extractor = const Value.absent(),
    this.version = const Value.absent(),
    this.itemStamp = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextTry = const Value.absent(),
    this.error = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExtractorRunsCompanion.insert({
    required String itemId,
    required String extractor,
    required int version,
    this.itemStamp = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextTry = const Value.absent(),
    this.error = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : itemId = Value(itemId),
       extractor = Value(extractor),
       version = Value(version);
  static Insertable<ExtractorRun> custom({
    Expression<String>? itemId,
    Expression<String>? extractor,
    Expression<int>? version,
    Expression<String>? itemStamp,
    Expression<int>? attempts,
    Expression<int>? nextTry,
    Expression<String>? error,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemId != null) 'item_id': itemId,
      if (extractor != null) 'extractor': extractor,
      if (version != null) 'version': version,
      if (itemStamp != null) 'item_stamp': itemStamp,
      if (attempts != null) 'attempts': attempts,
      if (nextTry != null) 'next_try': nextTry,
      if (error != null) 'error': error,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExtractorRunsCompanion copyWith({
    Value<String>? itemId,
    Value<String>? extractor,
    Value<int>? version,
    Value<String?>? itemStamp,
    Value<int>? attempts,
    Value<int?>? nextTry,
    Value<String?>? error,
    Value<int>? rowid,
  }) {
    return ExtractorRunsCompanion(
      itemId: itemId ?? this.itemId,
      extractor: extractor ?? this.extractor,
      version: version ?? this.version,
      itemStamp: itemStamp ?? this.itemStamp,
      attempts: attempts ?? this.attempts,
      nextTry: nextTry ?? this.nextTry,
      error: error ?? this.error,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (extractor.present) {
      map['extractor'] = Variable<String>(extractor.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (itemStamp.present) {
      map['item_stamp'] = Variable<String>(itemStamp.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (nextTry.present) {
      map['next_try'] = Variable<int>(nextTry.value);
    }
    if (error.present) {
      map['error'] = Variable<String>(error.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExtractorRunsCompanion(')
          ..write('itemId: $itemId, ')
          ..write('extractor: $extractor, ')
          ..write('version: $version, ')
          ..write('itemStamp: $itemStamp, ')
          ..write('attempts: $attempts, ')
          ..write('nextTry: $nextTry, ')
          ..write('error: $error, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FoldersTable extends Folders with TableInfo<$FoldersTable, Folder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoldersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shapeMeta = const VerificationMeta('shape');
  @override
  late final GeneratedColumn<String> shape = GeneratedColumn<String>(
    'shape',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdByAiMeta = const VerificationMeta(
    'createdByAi',
  );
  @override
  late final GeneratedColumn<bool> createdByAi = GeneratedColumn<bool>(
    'created_by_ai',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("created_by_ai" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<FolderView, String> view =
      GeneratedColumn<String>(
        'view',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(FolderView.auto.name),
      ).withConverter<FolderView>($FoldersTable.$converterview);
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hiddenMeta = const VerificationMeta('hidden');
  @override
  late final GeneratedColumn<bool> hidden = GeneratedColumn<bool>(
    'hidden',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hidden" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    icon,
    shape,
    color,
    parentId,
    sortOrder,
    createdByAi,
    view,
    deletedAt,
    hidden,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'folders';
  @override
  VerificationContext validateIntegrity(
    Insertable<Folder> instance, {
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
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    } else if (isInserting) {
      context.missing(_iconMeta);
    }
    if (data.containsKey('shape')) {
      context.handle(
        _shapeMeta,
        shape.isAcceptableOrUnknown(data['shape']!, _shapeMeta),
      );
    } else if (isInserting) {
      context.missing(_shapeMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('created_by_ai')) {
      context.handle(
        _createdByAiMeta,
        createdByAi.isAcceptableOrUnknown(
          data['created_by_ai']!,
          _createdByAiMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('hidden')) {
      context.handle(
        _hiddenMeta,
        hidden.isAcceptableOrUnknown(data['hidden']!, _hiddenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Folder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Folder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      shape: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shape'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      ),
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_id'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdByAi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}created_by_ai'],
      )!,
      view: $FoldersTable.$converterview.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}view'],
        )!,
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      hidden: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hidden'],
      )!,
    );
  }

  @override
  $FoldersTable createAlias(String alias) {
    return $FoldersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<FolderView, String, String> $converterview =
      const EnumNameConverter<FolderView>(FolderView.values);
}

class Folder extends DataClass implements Insertable<Folder> {
  final String id;
  final String name;

  /// Имя иконки Material Symbols.
  final String icon;

  /// Имя формы значка (BadgeShape.name).
  final String shape;

  /// Цвет из FolderPalette; без выбора — по месту в списке.
  final String? color;

  /// Папка, в которой лежит эта (v11); null — верхняя. Глубина руками до трёх (`FolderTree`).
  final String? parentId;
  final int sortOrder;
  final bool createdByAi;
  final FolderView view;
  final DateTime? deletedAt;

  /// Скрытая папка (v14): в базе только пока скрытое открыто, на диске — запечатанной.
  /// Ставится всему поддереву: вложенная в скрытую тоже скрыта.
  final bool hidden;
  const Folder({
    required this.id,
    required this.name,
    required this.icon,
    required this.shape,
    this.color,
    this.parentId,
    required this.sortOrder,
    required this.createdByAi,
    required this.view,
    this.deletedAt,
    required this.hidden,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['icon'] = Variable<String>(icon);
    map['shape'] = Variable<String>(shape);
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<String>(color);
    }
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_by_ai'] = Variable<bool>(createdByAi);
    {
      map['view'] = Variable<String>($FoldersTable.$converterview.toSql(view));
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['hidden'] = Variable<bool>(hidden);
    return map;
  }

  FoldersCompanion toCompanion(bool nullToAbsent) {
    return FoldersCompanion(
      id: Value(id),
      name: Value(name),
      icon: Value(icon),
      shape: Value(shape),
      color: color == null && nullToAbsent
          ? const Value.absent()
          : Value(color),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
      sortOrder: Value(sortOrder),
      createdByAi: Value(createdByAi),
      view: Value(view),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      hidden: Value(hidden),
    );
  }

  factory Folder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Folder(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      icon: serializer.fromJson<String>(json['icon']),
      shape: serializer.fromJson<String>(json['shape']),
      color: serializer.fromJson<String?>(json['color']),
      parentId: serializer.fromJson<String?>(json['parentId']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdByAi: serializer.fromJson<bool>(json['createdByAi']),
      view: $FoldersTable.$converterview.fromJson(
        serializer.fromJson<String>(json['view']),
      ),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      hidden: serializer.fromJson<bool>(json['hidden']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'icon': serializer.toJson<String>(icon),
      'shape': serializer.toJson<String>(shape),
      'color': serializer.toJson<String?>(color),
      'parentId': serializer.toJson<String?>(parentId),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdByAi': serializer.toJson<bool>(createdByAi),
      'view': serializer.toJson<String>(
        $FoldersTable.$converterview.toJson(view),
      ),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'hidden': serializer.toJson<bool>(hidden),
    };
  }

  Folder copyWith({
    String? id,
    String? name,
    String? icon,
    String? shape,
    Value<String?> color = const Value.absent(),
    Value<String?> parentId = const Value.absent(),
    int? sortOrder,
    bool? createdByAi,
    FolderView? view,
    Value<DateTime?> deletedAt = const Value.absent(),
    bool? hidden,
  }) => Folder(
    id: id ?? this.id,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    shape: shape ?? this.shape,
    color: color.present ? color.value : this.color,
    parentId: parentId.present ? parentId.value : this.parentId,
    sortOrder: sortOrder ?? this.sortOrder,
    createdByAi: createdByAi ?? this.createdByAi,
    view: view ?? this.view,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    hidden: hidden ?? this.hidden,
  );
  Folder copyWithCompanion(FoldersCompanion data) {
    return Folder(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      icon: data.icon.present ? data.icon.value : this.icon,
      shape: data.shape.present ? data.shape.value : this.shape,
      color: data.color.present ? data.color.value : this.color,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdByAi: data.createdByAi.present
          ? data.createdByAi.value
          : this.createdByAi,
      view: data.view.present ? data.view.value : this.view,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      hidden: data.hidden.present ? data.hidden.value : this.hidden,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Folder(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('shape: $shape, ')
          ..write('color: $color, ')
          ..write('parentId: $parentId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdByAi: $createdByAi, ')
          ..write('view: $view, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hidden: $hidden')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    icon,
    shape,
    color,
    parentId,
    sortOrder,
    createdByAi,
    view,
    deletedAt,
    hidden,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Folder &&
          other.id == this.id &&
          other.name == this.name &&
          other.icon == this.icon &&
          other.shape == this.shape &&
          other.color == this.color &&
          other.parentId == this.parentId &&
          other.sortOrder == this.sortOrder &&
          other.createdByAi == this.createdByAi &&
          other.view == this.view &&
          other.deletedAt == this.deletedAt &&
          other.hidden == this.hidden);
}

class FoldersCompanion extends UpdateCompanion<Folder> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> icon;
  final Value<String> shape;
  final Value<String?> color;
  final Value<String?> parentId;
  final Value<int> sortOrder;
  final Value<bool> createdByAi;
  final Value<FolderView> view;
  final Value<DateTime?> deletedAt;
  final Value<bool> hidden;
  final Value<int> rowid;
  const FoldersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.shape = const Value.absent(),
    this.color = const Value.absent(),
    this.parentId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdByAi = const Value.absent(),
    this.view = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.hidden = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FoldersCompanion.insert({
    required String id,
    required String name,
    required String icon,
    required String shape,
    this.color = const Value.absent(),
    this.parentId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdByAi = const Value.absent(),
    this.view = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.hidden = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       icon = Value(icon),
       shape = Value(shape);
  static Insertable<Folder> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? icon,
    Expression<String>? shape,
    Expression<String>? color,
    Expression<String>? parentId,
    Expression<int>? sortOrder,
    Expression<bool>? createdByAi,
    Expression<String>? view,
    Expression<DateTime>? deletedAt,
    Expression<bool>? hidden,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (icon != null) 'icon': icon,
      if (shape != null) 'shape': shape,
      if (color != null) 'color': color,
      if (parentId != null) 'parent_id': parentId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdByAi != null) 'created_by_ai': createdByAi,
      if (view != null) 'view': view,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (hidden != null) 'hidden': hidden,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FoldersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? icon,
    Value<String>? shape,
    Value<String?>? color,
    Value<String?>? parentId,
    Value<int>? sortOrder,
    Value<bool>? createdByAi,
    Value<FolderView>? view,
    Value<DateTime?>? deletedAt,
    Value<bool>? hidden,
    Value<int>? rowid,
  }) {
    return FoldersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      shape: shape ?? this.shape,
      color: color ?? this.color,
      parentId: parentId ?? this.parentId,
      sortOrder: sortOrder ?? this.sortOrder,
      createdByAi: createdByAi ?? this.createdByAi,
      view: view ?? this.view,
      deletedAt: deletedAt ?? this.deletedAt,
      hidden: hidden ?? this.hidden,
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
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (shape.present) {
      map['shape'] = Variable<String>(shape.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdByAi.present) {
      map['created_by_ai'] = Variable<bool>(createdByAi.value);
    }
    if (view.present) {
      map['view'] = Variable<String>(
        $FoldersTable.$converterview.toSql(view.value),
      );
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (hidden.present) {
      map['hidden'] = Variable<bool>(hidden.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoldersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('shape: $shape, ')
          ..write('color: $color, ')
          ..write('parentId: $parentId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdByAi: $createdByAi, ')
          ..write('view: $view, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('hidden: $hidden, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TagsTable extends Tags with TableInfo<$TagsTable, Tag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagsTable(this.attachedDatabase, [this._alias]);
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
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TagIconKind, String> iconKind =
      GeneratedColumn<String>(
        'icon_kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(TagIconKind.symbol.name),
      ).withConverter<TagIconKind>($TagsTable.$convertericonKind);
  static const VerificationMeta _iconValueMeta = const VerificationMeta(
    'iconValue',
  );
  @override
  late final GeneratedColumn<String> iconValue = GeneratedColumn<String>(
    'icon_value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('label'),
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
  static const VerificationMeta _pinOrderMeta = const VerificationMeta(
    'pinOrder',
  );
  @override
  late final GeneratedColumn<int> pinOrder = GeneratedColumn<int>(
    'pin_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
    iconKind,
    iconValue,
    pinned,
    pinOrder,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<Tag> instance, {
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
    if (data.containsKey('icon_value')) {
      context.handle(
        _iconValueMeta,
        iconValue.isAcceptableOrUnknown(data['icon_value']!, _iconValueMeta),
      );
    }
    if (data.containsKey('pinned')) {
      context.handle(
        _pinnedMeta,
        pinned.isAcceptableOrUnknown(data['pinned']!, _pinnedMeta),
      );
    }
    if (data.containsKey('pin_order')) {
      context.handle(
        _pinOrderMeta,
        pinOrder.isAcceptableOrUnknown(data['pin_order']!, _pinOrderMeta),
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
  Tag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tag(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      iconKind: $TagsTable.$convertericonKind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}icon_kind'],
        )!,
      ),
      iconValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_value'],
      )!,
      pinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pinned'],
      )!,
      pinOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pin_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TagsTable createAlias(String alias) {
    return $TagsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TagIconKind, String, String> $convertericonKind =
      const EnumNameConverter<TagIconKind>(TagIconKind.values);
}

class Tag extends DataClass implements Insertable<Tag> {
  final String id;

  /// Нормализованное имя (normalizeTagName), второй тег с тем же именем не заводится.
  final String name;
  final TagIconKind iconKind;
  final String iconValue;
  final bool pinned;
  final int pinOrder;
  final DateTime createdAt;
  const Tag({
    required this.id,
    required this.name,
    required this.iconKind,
    required this.iconValue,
    required this.pinned,
    required this.pinOrder,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    {
      map['icon_kind'] = Variable<String>(
        $TagsTable.$convertericonKind.toSql(iconKind),
      );
    }
    map['icon_value'] = Variable<String>(iconValue);
    map['pinned'] = Variable<bool>(pinned);
    map['pin_order'] = Variable<int>(pinOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  TagsCompanion toCompanion(bool nullToAbsent) {
    return TagsCompanion(
      id: Value(id),
      name: Value(name),
      iconKind: Value(iconKind),
      iconValue: Value(iconValue),
      pinned: Value(pinned),
      pinOrder: Value(pinOrder),
      createdAt: Value(createdAt),
    );
  }

  factory Tag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Tag(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      iconKind: $TagsTable.$convertericonKind.fromJson(
        serializer.fromJson<String>(json['iconKind']),
      ),
      iconValue: serializer.fromJson<String>(json['iconValue']),
      pinned: serializer.fromJson<bool>(json['pinned']),
      pinOrder: serializer.fromJson<int>(json['pinOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'iconKind': serializer.toJson<String>(
        $TagsTable.$convertericonKind.toJson(iconKind),
      ),
      'iconValue': serializer.toJson<String>(iconValue),
      'pinned': serializer.toJson<bool>(pinned),
      'pinOrder': serializer.toJson<int>(pinOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Tag copyWith({
    String? id,
    String? name,
    TagIconKind? iconKind,
    String? iconValue,
    bool? pinned,
    int? pinOrder,
    DateTime? createdAt,
  }) => Tag(
    id: id ?? this.id,
    name: name ?? this.name,
    iconKind: iconKind ?? this.iconKind,
    iconValue: iconValue ?? this.iconValue,
    pinned: pinned ?? this.pinned,
    pinOrder: pinOrder ?? this.pinOrder,
    createdAt: createdAt ?? this.createdAt,
  );
  Tag copyWithCompanion(TagsCompanion data) {
    return Tag(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      iconKind: data.iconKind.present ? data.iconKind.value : this.iconKind,
      iconValue: data.iconValue.present ? data.iconValue.value : this.iconValue,
      pinned: data.pinned.present ? data.pinned.value : this.pinned,
      pinOrder: data.pinOrder.present ? data.pinOrder.value : this.pinOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Tag(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('iconKind: $iconKind, ')
          ..write('iconValue: $iconValue, ')
          ..write('pinned: $pinned, ')
          ..write('pinOrder: $pinOrder, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, iconKind, iconValue, pinned, pinOrder, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Tag &&
          other.id == this.id &&
          other.name == this.name &&
          other.iconKind == this.iconKind &&
          other.iconValue == this.iconValue &&
          other.pinned == this.pinned &&
          other.pinOrder == this.pinOrder &&
          other.createdAt == this.createdAt);
}

class TagsCompanion extends UpdateCompanion<Tag> {
  final Value<String> id;
  final Value<String> name;
  final Value<TagIconKind> iconKind;
  final Value<String> iconValue;
  final Value<bool> pinned;
  final Value<int> pinOrder;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const TagsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.iconKind = const Value.absent(),
    this.iconValue = const Value.absent(),
    this.pinned = const Value.absent(),
    this.pinOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TagsCompanion.insert({
    required String id,
    required String name,
    this.iconKind = const Value.absent(),
    this.iconValue = const Value.absent(),
    this.pinned = const Value.absent(),
    this.pinOrder = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<Tag> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? iconKind,
    Expression<String>? iconValue,
    Expression<bool>? pinned,
    Expression<int>? pinOrder,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (iconKind != null) 'icon_kind': iconKind,
      if (iconValue != null) 'icon_value': iconValue,
      if (pinned != null) 'pinned': pinned,
      if (pinOrder != null) 'pin_order': pinOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TagsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<TagIconKind>? iconKind,
    Value<String>? iconValue,
    Value<bool>? pinned,
    Value<int>? pinOrder,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return TagsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      iconKind: iconKind ?? this.iconKind,
      iconValue: iconValue ?? this.iconValue,
      pinned: pinned ?? this.pinned,
      pinOrder: pinOrder ?? this.pinOrder,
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
    if (iconKind.present) {
      map['icon_kind'] = Variable<String>(
        $TagsTable.$convertericonKind.toSql(iconKind.value),
      );
    }
    if (iconValue.present) {
      map['icon_value'] = Variable<String>(iconValue.value);
    }
    if (pinned.present) {
      map['pinned'] = Variable<bool>(pinned.value);
    }
    if (pinOrder.present) {
      map['pin_order'] = Variable<int>(pinOrder.value);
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
    return (StringBuffer('TagsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('iconKind: $iconKind, ')
          ..write('iconValue: $iconValue, ')
          ..write('pinned: $pinned, ')
          ..write('pinOrder: $pinOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ItemTagsTable extends ItemTags with TableInfo<$ItemTagsTable, ItemTag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  @override
  late final GeneratedColumn<String> tagId = GeneratedColumn<String>(
    'tag_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TagSource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TagSource>($ItemTagsTable.$convertersource);
  @override
  List<GeneratedColumn> get $columns => [itemId, tagId, source];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'item_tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemTag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tagIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemId, tagId};
  @override
  ItemTag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemTag(
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag_id'],
      )!,
      source: $ItemTagsTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
    );
  }

  @override
  $ItemTagsTable createAlias(String alias) {
    return $ItemTagsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TagSource, String, String> $convertersource =
      const EnumNameConverter<TagSource>(TagSource.values);
}

class ItemTag extends DataClass implements Insertable<ItemTag> {
  final String itemId;
  final String tagId;
  final TagSource source;
  const ItemTag({
    required this.itemId,
    required this.tagId,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_id'] = Variable<String>(itemId);
    map['tag_id'] = Variable<String>(tagId);
    {
      map['source'] = Variable<String>(
        $ItemTagsTable.$convertersource.toSql(source),
      );
    }
    return map;
  }

  ItemTagsCompanion toCompanion(bool nullToAbsent) {
    return ItemTagsCompanion(
      itemId: Value(itemId),
      tagId: Value(tagId),
      source: Value(source),
    );
  }

  factory ItemTag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemTag(
      itemId: serializer.fromJson<String>(json['itemId']),
      tagId: serializer.fromJson<String>(json['tagId']),
      source: $ItemTagsTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemId': serializer.toJson<String>(itemId),
      'tagId': serializer.toJson<String>(tagId),
      'source': serializer.toJson<String>(
        $ItemTagsTable.$convertersource.toJson(source),
      ),
    };
  }

  ItemTag copyWith({String? itemId, String? tagId, TagSource? source}) =>
      ItemTag(
        itemId: itemId ?? this.itemId,
        tagId: tagId ?? this.tagId,
        source: source ?? this.source,
      );
  ItemTag copyWithCompanion(ItemTagsCompanion data) {
    return ItemTag(
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemTag(')
          ..write('itemId: $itemId, ')
          ..write('tagId: $tagId, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(itemId, tagId, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemTag &&
          other.itemId == this.itemId &&
          other.tagId == this.tagId &&
          other.source == this.source);
}

class ItemTagsCompanion extends UpdateCompanion<ItemTag> {
  final Value<String> itemId;
  final Value<String> tagId;
  final Value<TagSource> source;
  final Value<int> rowid;
  const ItemTagsCompanion({
    this.itemId = const Value.absent(),
    this.tagId = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItemTagsCompanion.insert({
    required String itemId,
    required String tagId,
    required TagSource source,
    this.rowid = const Value.absent(),
  }) : itemId = Value(itemId),
       tagId = Value(tagId),
       source = Value(source);
  static Insertable<ItemTag> custom({
    Expression<String>? itemId,
    Expression<String>? tagId,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemId != null) 'item_id': itemId,
      if (tagId != null) 'tag_id': tagId,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItemTagsCompanion copyWith({
    Value<String>? itemId,
    Value<String>? tagId,
    Value<TagSource>? source,
    Value<int>? rowid,
  }) {
    return ItemTagsCompanion(
      itemId: itemId ?? this.itemId,
      tagId: tagId ?? this.tagId,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<String>(tagId.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $ItemTagsTable.$convertersource.toSql(source.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemTagsCompanion(')
          ..write('itemId: $itemId, ')
          ..write('tagId: $tagId, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RulesTable extends Rules with TableInfo<$RulesTable, Rule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RulesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<RuleConditionKind, String>
  conditionKind = GeneratedColumn<String>(
    'condition_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<RuleConditionKind>($RulesTable.$converterconditionKind);
  static const VerificationMeta _conditionValueMeta = const VerificationMeta(
    'conditionValue',
  );
  @override
  late final GeneratedColumn<String> conditionValue = GeneratedColumn<String>(
    'condition_value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<RuleActionKind, String>
  actionKind = GeneratedColumn<String>(
    'action_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<RuleActionKind>($RulesTable.$converteractionKind);
  static const VerificationMeta _actionValueMeta = const VerificationMeta(
    'actionValue',
  );
  @override
  late final GeneratedColumn<String> actionValue = GeneratedColumn<String>(
    'action_value',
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
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    conditionKind,
    conditionValue,
    actionKind,
    actionValue,
    enabled,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rules';
  @override
  VerificationContext validateIntegrity(
    Insertable<Rule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('condition_value')) {
      context.handle(
        _conditionValueMeta,
        conditionValue.isAcceptableOrUnknown(
          data['condition_value']!,
          _conditionValueMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conditionValueMeta);
    }
    if (data.containsKey('action_value')) {
      context.handle(
        _actionValueMeta,
        actionValue.isAcceptableOrUnknown(
          data['action_value']!,
          _actionValueMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_actionValueMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Rule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Rule(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      conditionKind: $RulesTable.$converterconditionKind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}condition_kind'],
        )!,
      ),
      conditionValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}condition_value'],
      )!,
      actionKind: $RulesTable.$converteractionKind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}action_kind'],
        )!,
      ),
      actionValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action_value'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $RulesTable createAlias(String alias) {
    return $RulesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<RuleConditionKind, String, String>
  $converterconditionKind = const EnumNameConverter<RuleConditionKind>(
    RuleConditionKind.values,
  );
  static JsonTypeConverter2<RuleActionKind, String, String>
  $converteractionKind = const EnumNameConverter<RuleActionKind>(
    RuleActionKind.values,
  );
}

class Rule extends DataClass implements Insertable<Rule> {
  final String id;
  final RuleConditionKind conditionKind;
  final String conditionValue;
  final RuleActionKind actionKind;
  final String actionValue;
  final bool enabled;
  final int sortOrder;
  const Rule({
    required this.id,
    required this.conditionKind,
    required this.conditionValue,
    required this.actionKind,
    required this.actionValue,
    required this.enabled,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['condition_kind'] = Variable<String>(
        $RulesTable.$converterconditionKind.toSql(conditionKind),
      );
    }
    map['condition_value'] = Variable<String>(conditionValue);
    {
      map['action_kind'] = Variable<String>(
        $RulesTable.$converteractionKind.toSql(actionKind),
      );
    }
    map['action_value'] = Variable<String>(actionValue);
    map['enabled'] = Variable<bool>(enabled);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  RulesCompanion toCompanion(bool nullToAbsent) {
    return RulesCompanion(
      id: Value(id),
      conditionKind: Value(conditionKind),
      conditionValue: Value(conditionValue),
      actionKind: Value(actionKind),
      actionValue: Value(actionValue),
      enabled: Value(enabled),
      sortOrder: Value(sortOrder),
    );
  }

  factory Rule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Rule(
      id: serializer.fromJson<String>(json['id']),
      conditionKind: $RulesTable.$converterconditionKind.fromJson(
        serializer.fromJson<String>(json['conditionKind']),
      ),
      conditionValue: serializer.fromJson<String>(json['conditionValue']),
      actionKind: $RulesTable.$converteractionKind.fromJson(
        serializer.fromJson<String>(json['actionKind']),
      ),
      actionValue: serializer.fromJson<String>(json['actionValue']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'conditionKind': serializer.toJson<String>(
        $RulesTable.$converterconditionKind.toJson(conditionKind),
      ),
      'conditionValue': serializer.toJson<String>(conditionValue),
      'actionKind': serializer.toJson<String>(
        $RulesTable.$converteractionKind.toJson(actionKind),
      ),
      'actionValue': serializer.toJson<String>(actionValue),
      'enabled': serializer.toJson<bool>(enabled),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  Rule copyWith({
    String? id,
    RuleConditionKind? conditionKind,
    String? conditionValue,
    RuleActionKind? actionKind,
    String? actionValue,
    bool? enabled,
    int? sortOrder,
  }) => Rule(
    id: id ?? this.id,
    conditionKind: conditionKind ?? this.conditionKind,
    conditionValue: conditionValue ?? this.conditionValue,
    actionKind: actionKind ?? this.actionKind,
    actionValue: actionValue ?? this.actionValue,
    enabled: enabled ?? this.enabled,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  Rule copyWithCompanion(RulesCompanion data) {
    return Rule(
      id: data.id.present ? data.id.value : this.id,
      conditionKind: data.conditionKind.present
          ? data.conditionKind.value
          : this.conditionKind,
      conditionValue: data.conditionValue.present
          ? data.conditionValue.value
          : this.conditionValue,
      actionKind: data.actionKind.present
          ? data.actionKind.value
          : this.actionKind,
      actionValue: data.actionValue.present
          ? data.actionValue.value
          : this.actionValue,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Rule(')
          ..write('id: $id, ')
          ..write('conditionKind: $conditionKind, ')
          ..write('conditionValue: $conditionValue, ')
          ..write('actionKind: $actionKind, ')
          ..write('actionValue: $actionValue, ')
          ..write('enabled: $enabled, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    conditionKind,
    conditionValue,
    actionKind,
    actionValue,
    enabled,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Rule &&
          other.id == this.id &&
          other.conditionKind == this.conditionKind &&
          other.conditionValue == this.conditionValue &&
          other.actionKind == this.actionKind &&
          other.actionValue == this.actionValue &&
          other.enabled == this.enabled &&
          other.sortOrder == this.sortOrder);
}

class RulesCompanion extends UpdateCompanion<Rule> {
  final Value<String> id;
  final Value<RuleConditionKind> conditionKind;
  final Value<String> conditionValue;
  final Value<RuleActionKind> actionKind;
  final Value<String> actionValue;
  final Value<bool> enabled;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const RulesCompanion({
    this.id = const Value.absent(),
    this.conditionKind = const Value.absent(),
    this.conditionValue = const Value.absent(),
    this.actionKind = const Value.absent(),
    this.actionValue = const Value.absent(),
    this.enabled = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RulesCompanion.insert({
    required String id,
    required RuleConditionKind conditionKind,
    required String conditionValue,
    required RuleActionKind actionKind,
    required String actionValue,
    this.enabled = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       conditionKind = Value(conditionKind),
       conditionValue = Value(conditionValue),
       actionKind = Value(actionKind),
       actionValue = Value(actionValue);
  static Insertable<Rule> custom({
    Expression<String>? id,
    Expression<String>? conditionKind,
    Expression<String>? conditionValue,
    Expression<String>? actionKind,
    Expression<String>? actionValue,
    Expression<bool>? enabled,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (conditionKind != null) 'condition_kind': conditionKind,
      if (conditionValue != null) 'condition_value': conditionValue,
      if (actionKind != null) 'action_kind': actionKind,
      if (actionValue != null) 'action_value': actionValue,
      if (enabled != null) 'enabled': enabled,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RulesCompanion copyWith({
    Value<String>? id,
    Value<RuleConditionKind>? conditionKind,
    Value<String>? conditionValue,
    Value<RuleActionKind>? actionKind,
    Value<String>? actionValue,
    Value<bool>? enabled,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return RulesCompanion(
      id: id ?? this.id,
      conditionKind: conditionKind ?? this.conditionKind,
      conditionValue: conditionValue ?? this.conditionValue,
      actionKind: actionKind ?? this.actionKind,
      actionValue: actionValue ?? this.actionValue,
      enabled: enabled ?? this.enabled,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (conditionKind.present) {
      map['condition_kind'] = Variable<String>(
        $RulesTable.$converterconditionKind.toSql(conditionKind.value),
      );
    }
    if (conditionValue.present) {
      map['condition_value'] = Variable<String>(conditionValue.value);
    }
    if (actionKind.present) {
      map['action_kind'] = Variable<String>(
        $RulesTable.$converteractionKind.toSql(actionKind.value),
      );
    }
    if (actionValue.present) {
      map['action_value'] = Variable<String>(actionValue.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RulesCompanion(')
          ..write('id: $id, ')
          ..write('conditionKind: $conditionKind, ')
          ..write('conditionValue: $conditionValue, ')
          ..write('actionKind: $actionKind, ')
          ..write('actionValue: $actionValue, ')
          ..write('enabled: $enabled, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LinksTable extends Links with TableInfo<$LinksTable, Link> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _fromIdMeta = const VerificationMeta('fromId');
  @override
  late final GeneratedColumn<String> fromId = GeneratedColumn<String>(
    'from_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toIdMeta = const VerificationMeta('toId');
  @override
  late final GeneratedColumn<String> toId = GeneratedColumn<String>(
    'to_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<LinkSource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<LinkSource>($LinksTable.$convertersource);
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rejectedMeta = const VerificationMeta(
    'rejected',
  );
  @override
  late final GeneratedColumn<bool> rejected = GeneratedColumn<bool>(
    'rejected',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("rejected" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    fromId,
    toId,
    source,
    reason,
    rejected,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'links';
  @override
  VerificationContext validateIntegrity(
    Insertable<Link> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('from_id')) {
      context.handle(
        _fromIdMeta,
        fromId.isAcceptableOrUnknown(data['from_id']!, _fromIdMeta),
      );
    } else if (isInserting) {
      context.missing(_fromIdMeta);
    }
    if (data.containsKey('to_id')) {
      context.handle(
        _toIdMeta,
        toId.isAcceptableOrUnknown(data['to_id']!, _toIdMeta),
      );
    } else if (isInserting) {
      context.missing(_toIdMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('rejected')) {
      context.handle(
        _rejectedMeta,
        rejected.isAcceptableOrUnknown(data['rejected']!, _rejectedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {fromId, toId};
  @override
  Link map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Link(
      fromId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_id'],
      )!,
      toId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_id'],
      )!,
      source: $LinksTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      rejected: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}rejected'],
      )!,
    );
  }

  @override
  $LinksTable createAlias(String alias) {
    return $LinksTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<LinkSource, String, String> $convertersource =
      const EnumNameConverter<LinkSource>(LinkSource.values);
}

class Link extends DataClass implements Insertable<Link> {
  final String fromId;
  final String toId;
  final LinkSource source;
  final String? reason;
  final bool rejected;
  const Link({
    required this.fromId,
    required this.toId,
    required this.source,
    this.reason,
    required this.rejected,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['from_id'] = Variable<String>(fromId);
    map['to_id'] = Variable<String>(toId);
    {
      map['source'] = Variable<String>(
        $LinksTable.$convertersource.toSql(source),
      );
    }
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    map['rejected'] = Variable<bool>(rejected);
    return map;
  }

  LinksCompanion toCompanion(bool nullToAbsent) {
    return LinksCompanion(
      fromId: Value(fromId),
      toId: Value(toId),
      source: Value(source),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      rejected: Value(rejected),
    );
  }

  factory Link.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Link(
      fromId: serializer.fromJson<String>(json['fromId']),
      toId: serializer.fromJson<String>(json['toId']),
      source: $LinksTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
      reason: serializer.fromJson<String?>(json['reason']),
      rejected: serializer.fromJson<bool>(json['rejected']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'fromId': serializer.toJson<String>(fromId),
      'toId': serializer.toJson<String>(toId),
      'source': serializer.toJson<String>(
        $LinksTable.$convertersource.toJson(source),
      ),
      'reason': serializer.toJson<String?>(reason),
      'rejected': serializer.toJson<bool>(rejected),
    };
  }

  Link copyWith({
    String? fromId,
    String? toId,
    LinkSource? source,
    Value<String?> reason = const Value.absent(),
    bool? rejected,
  }) => Link(
    fromId: fromId ?? this.fromId,
    toId: toId ?? this.toId,
    source: source ?? this.source,
    reason: reason.present ? reason.value : this.reason,
    rejected: rejected ?? this.rejected,
  );
  Link copyWithCompanion(LinksCompanion data) {
    return Link(
      fromId: data.fromId.present ? data.fromId.value : this.fromId,
      toId: data.toId.present ? data.toId.value : this.toId,
      source: data.source.present ? data.source.value : this.source,
      reason: data.reason.present ? data.reason.value : this.reason,
      rejected: data.rejected.present ? data.rejected.value : this.rejected,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Link(')
          ..write('fromId: $fromId, ')
          ..write('toId: $toId, ')
          ..write('source: $source, ')
          ..write('reason: $reason, ')
          ..write('rejected: $rejected')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(fromId, toId, source, reason, rejected);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Link &&
          other.fromId == this.fromId &&
          other.toId == this.toId &&
          other.source == this.source &&
          other.reason == this.reason &&
          other.rejected == this.rejected);
}

class LinksCompanion extends UpdateCompanion<Link> {
  final Value<String> fromId;
  final Value<String> toId;
  final Value<LinkSource> source;
  final Value<String?> reason;
  final Value<bool> rejected;
  final Value<int> rowid;
  const LinksCompanion({
    this.fromId = const Value.absent(),
    this.toId = const Value.absent(),
    this.source = const Value.absent(),
    this.reason = const Value.absent(),
    this.rejected = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LinksCompanion.insert({
    required String fromId,
    required String toId,
    required LinkSource source,
    this.reason = const Value.absent(),
    this.rejected = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : fromId = Value(fromId),
       toId = Value(toId),
       source = Value(source);
  static Insertable<Link> custom({
    Expression<String>? fromId,
    Expression<String>? toId,
    Expression<String>? source,
    Expression<String>? reason,
    Expression<bool>? rejected,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (fromId != null) 'from_id': fromId,
      if (toId != null) 'to_id': toId,
      if (source != null) 'source': source,
      if (reason != null) 'reason': reason,
      if (rejected != null) 'rejected': rejected,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LinksCompanion copyWith({
    Value<String>? fromId,
    Value<String>? toId,
    Value<LinkSource>? source,
    Value<String?>? reason,
    Value<bool>? rejected,
    Value<int>? rowid,
  }) {
    return LinksCompanion(
      fromId: fromId ?? this.fromId,
      toId: toId ?? this.toId,
      source: source ?? this.source,
      reason: reason ?? this.reason,
      rejected: rejected ?? this.rejected,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (fromId.present) {
      map['from_id'] = Variable<String>(fromId.value);
    }
    if (toId.present) {
      map['to_id'] = Variable<String>(toId.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $LinksTable.$convertersource.toSql(source.value),
      );
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (rejected.present) {
      map['rejected'] = Variable<bool>(rejected.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LinksCompanion(')
          ..write('fromId: $fromId, ')
          ..write('toId: $toId, ')
          ..write('source: $source, ')
          ..write('reason: $reason, ')
          ..write('rejected: $rejected, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AiJobsTable extends AiJobs with TableInfo<$AiJobsTable, AiJob> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AiJobsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextTryAtMeta = const VerificationMeta(
    'nextTryAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextTryAt = GeneratedColumn<DateTime>(
    'next_try_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    itemId,
    kind,
    attempts,
    nextTryAt,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ai_jobs';
  @override
  VerificationContext validateIntegrity(
    Insertable<AiJob> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('next_try_at')) {
      context.handle(
        _nextTryAtMeta,
        nextTryAt.isAcceptableOrUnknown(data['next_try_at']!, _nextTryAtMeta),
      );
    } else if (isInserting) {
      context.missing(_nextTryAtMeta);
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemId};
  @override
  AiJob map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AiJob(
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      nextTryAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_try_at'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $AiJobsTable createAlias(String alias) {
    return $AiJobsTable(attachedDatabase, alias);
  }
}

class AiJob extends DataClass implements Insertable<AiJob> {
  final String itemId;
  final String kind;
  final int attempts;
  final DateTime nextTryAt;
  final String? lastError;
  const AiJob({
    required this.itemId,
    required this.kind,
    required this.attempts,
    required this.nextTryAt,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_id'] = Variable<String>(itemId);
    map['kind'] = Variable<String>(kind);
    map['attempts'] = Variable<int>(attempts);
    map['next_try_at'] = Variable<DateTime>(nextTryAt);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  AiJobsCompanion toCompanion(bool nullToAbsent) {
    return AiJobsCompanion(
      itemId: Value(itemId),
      kind: Value(kind),
      attempts: Value(attempts),
      nextTryAt: Value(nextTryAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory AiJob.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AiJob(
      itemId: serializer.fromJson<String>(json['itemId']),
      kind: serializer.fromJson<String>(json['kind']),
      attempts: serializer.fromJson<int>(json['attempts']),
      nextTryAt: serializer.fromJson<DateTime>(json['nextTryAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemId': serializer.toJson<String>(itemId),
      'kind': serializer.toJson<String>(kind),
      'attempts': serializer.toJson<int>(attempts),
      'nextTryAt': serializer.toJson<DateTime>(nextTryAt),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  AiJob copyWith({
    String? itemId,
    String? kind,
    int? attempts,
    DateTime? nextTryAt,
    Value<String?> lastError = const Value.absent(),
  }) => AiJob(
    itemId: itemId ?? this.itemId,
    kind: kind ?? this.kind,
    attempts: attempts ?? this.attempts,
    nextTryAt: nextTryAt ?? this.nextTryAt,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  AiJob copyWithCompanion(AiJobsCompanion data) {
    return AiJob(
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      kind: data.kind.present ? data.kind.value : this.kind,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      nextTryAt: data.nextTryAt.present ? data.nextTryAt.value : this.nextTryAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AiJob(')
          ..write('itemId: $itemId, ')
          ..write('kind: $kind, ')
          ..write('attempts: $attempts, ')
          ..write('nextTryAt: $nextTryAt, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(itemId, kind, attempts, nextTryAt, lastError);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AiJob &&
          other.itemId == this.itemId &&
          other.kind == this.kind &&
          other.attempts == this.attempts &&
          other.nextTryAt == this.nextTryAt &&
          other.lastError == this.lastError);
}

class AiJobsCompanion extends UpdateCompanion<AiJob> {
  final Value<String> itemId;
  final Value<String> kind;
  final Value<int> attempts;
  final Value<DateTime> nextTryAt;
  final Value<String?> lastError;
  final Value<int> rowid;
  const AiJobsCompanion({
    this.itemId = const Value.absent(),
    this.kind = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextTryAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AiJobsCompanion.insert({
    required String itemId,
    required String kind,
    this.attempts = const Value.absent(),
    required DateTime nextTryAt,
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : itemId = Value(itemId),
       kind = Value(kind),
       nextTryAt = Value(nextTryAt);
  static Insertable<AiJob> custom({
    Expression<String>? itemId,
    Expression<String>? kind,
    Expression<int>? attempts,
    Expression<DateTime>? nextTryAt,
    Expression<String>? lastError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemId != null) 'item_id': itemId,
      if (kind != null) 'kind': kind,
      if (attempts != null) 'attempts': attempts,
      if (nextTryAt != null) 'next_try_at': nextTryAt,
      if (lastError != null) 'last_error': lastError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AiJobsCompanion copyWith({
    Value<String>? itemId,
    Value<String>? kind,
    Value<int>? attempts,
    Value<DateTime>? nextTryAt,
    Value<String?>? lastError,
    Value<int>? rowid,
  }) {
    return AiJobsCompanion(
      itemId: itemId ?? this.itemId,
      kind: kind ?? this.kind,
      attempts: attempts ?? this.attempts,
      nextTryAt: nextTryAt ?? this.nextTryAt,
      lastError: lastError ?? this.lastError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (nextTryAt.present) {
      map['next_try_at'] = Variable<DateTime>(nextTryAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AiJobsCompanion(')
          ..write('itemId: $itemId, ')
          ..write('kind: $kind, ')
          ..write('attempts: $attempts, ')
          ..write('nextTryAt: $nextTryAt, ')
          ..write('lastError: $lastError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AiLogTable extends AiLog with TableInfo<$AiLogTable, AiLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AiLogTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _requestMeta = const VerificationMeta(
    'request',
  );
  @override
  late final GeneratedColumn<String> request = GeneratedColumn<String>(
    'request',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _responseMeta = const VerificationMeta(
    'response',
  );
  @override
  late final GeneratedColumn<String> response = GeneratedColumn<String>(
    'response',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _errorMeta = const VerificationMeta('error');
  @override
  late final GeneratedColumn<String> error = GeneratedColumn<String>(
    'error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    at,
    itemId,
    request,
    response,
    error,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ai_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<AiLogData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    }
    if (data.containsKey('request')) {
      context.handle(
        _requestMeta,
        request.isAcceptableOrUnknown(data['request']!, _requestMeta),
      );
    } else if (isInserting) {
      context.missing(_requestMeta);
    }
    if (data.containsKey('response')) {
      context.handle(
        _responseMeta,
        response.isAcceptableOrUnknown(data['response']!, _responseMeta),
      );
    }
    if (data.containsKey('error')) {
      context.handle(
        _errorMeta,
        error.isAcceptableOrUnknown(data['error']!, _errorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AiLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AiLogData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      ),
      request: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}request'],
      )!,
      response: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}response'],
      ),
      error: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error'],
      ),
    );
  }

  @override
  $AiLogTable createAlias(String alias) {
    return $AiLogTable(attachedDatabase, alias);
  }
}

class AiLogData extends DataClass implements Insertable<AiLogData> {
  final int id;
  final DateTime at;
  final String? itemId;
  final String request;
  final String? response;
  final String? error;
  const AiLogData({
    required this.id,
    required this.at,
    this.itemId,
    required this.request,
    this.response,
    this.error,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['at'] = Variable<DateTime>(at);
    if (!nullToAbsent || itemId != null) {
      map['item_id'] = Variable<String>(itemId);
    }
    map['request'] = Variable<String>(request);
    if (!nullToAbsent || response != null) {
      map['response'] = Variable<String>(response);
    }
    if (!nullToAbsent || error != null) {
      map['error'] = Variable<String>(error);
    }
    return map;
  }

  AiLogCompanion toCompanion(bool nullToAbsent) {
    return AiLogCompanion(
      id: Value(id),
      at: Value(at),
      itemId: itemId == null && nullToAbsent
          ? const Value.absent()
          : Value(itemId),
      request: Value(request),
      response: response == null && nullToAbsent
          ? const Value.absent()
          : Value(response),
      error: error == null && nullToAbsent
          ? const Value.absent()
          : Value(error),
    );
  }

  factory AiLogData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AiLogData(
      id: serializer.fromJson<int>(json['id']),
      at: serializer.fromJson<DateTime>(json['at']),
      itemId: serializer.fromJson<String?>(json['itemId']),
      request: serializer.fromJson<String>(json['request']),
      response: serializer.fromJson<String?>(json['response']),
      error: serializer.fromJson<String?>(json['error']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'at': serializer.toJson<DateTime>(at),
      'itemId': serializer.toJson<String?>(itemId),
      'request': serializer.toJson<String>(request),
      'response': serializer.toJson<String?>(response),
      'error': serializer.toJson<String?>(error),
    };
  }

  AiLogData copyWith({
    int? id,
    DateTime? at,
    Value<String?> itemId = const Value.absent(),
    String? request,
    Value<String?> response = const Value.absent(),
    Value<String?> error = const Value.absent(),
  }) => AiLogData(
    id: id ?? this.id,
    at: at ?? this.at,
    itemId: itemId.present ? itemId.value : this.itemId,
    request: request ?? this.request,
    response: response.present ? response.value : this.response,
    error: error.present ? error.value : this.error,
  );
  AiLogData copyWithCompanion(AiLogCompanion data) {
    return AiLogData(
      id: data.id.present ? data.id.value : this.id,
      at: data.at.present ? data.at.value : this.at,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      request: data.request.present ? data.request.value : this.request,
      response: data.response.present ? data.response.value : this.response,
      error: data.error.present ? data.error.value : this.error,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AiLogData(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('itemId: $itemId, ')
          ..write('request: $request, ')
          ..write('response: $response, ')
          ..write('error: $error')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, at, itemId, request, response, error);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AiLogData &&
          other.id == this.id &&
          other.at == this.at &&
          other.itemId == this.itemId &&
          other.request == this.request &&
          other.response == this.response &&
          other.error == this.error);
}

class AiLogCompanion extends UpdateCompanion<AiLogData> {
  final Value<int> id;
  final Value<DateTime> at;
  final Value<String?> itemId;
  final Value<String> request;
  final Value<String?> response;
  final Value<String?> error;
  const AiLogCompanion({
    this.id = const Value.absent(),
    this.at = const Value.absent(),
    this.itemId = const Value.absent(),
    this.request = const Value.absent(),
    this.response = const Value.absent(),
    this.error = const Value.absent(),
  });
  AiLogCompanion.insert({
    this.id = const Value.absent(),
    required DateTime at,
    this.itemId = const Value.absent(),
    required String request,
    this.response = const Value.absent(),
    this.error = const Value.absent(),
  }) : at = Value(at),
       request = Value(request);
  static Insertable<AiLogData> custom({
    Expression<int>? id,
    Expression<DateTime>? at,
    Expression<String>? itemId,
    Expression<String>? request,
    Expression<String>? response,
    Expression<String>? error,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (at != null) 'at': at,
      if (itemId != null) 'item_id': itemId,
      if (request != null) 'request': request,
      if (response != null) 'response': response,
      if (error != null) 'error': error,
    });
  }

  AiLogCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? at,
    Value<String?>? itemId,
    Value<String>? request,
    Value<String?>? response,
    Value<String?>? error,
  }) {
    return AiLogCompanion(
      id: id ?? this.id,
      at: at ?? this.at,
      itemId: itemId ?? this.itemId,
      request: request ?? this.request,
      response: response ?? this.response,
      error: error ?? this.error,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (request.present) {
      map['request'] = Variable<String>(request.value);
    }
    if (response.present) {
      map['response'] = Variable<String>(response.value);
    }
    if (error.present) {
      map['error'] = Variable<String>(error.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AiLogCompanion(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('itemId: $itemId, ')
          ..write('request: $request, ')
          ..write('response: $response, ')
          ..write('error: $error')
          ..write(')'))
        .toString();
  }
}

class $WordStatsTable extends WordStats
    with TableInfo<$WordStatsTable, WordStat> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordStatsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _wordMeta = const VerificationMeta('word');
  @override
  late final GeneratedColumn<String> word = GeneratedColumn<String>(
    'word',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetKindMeta = const VerificationMeta(
    'targetKind',
  );
  @override
  late final GeneratedColumn<String> targetKind = GeneratedColumn<String>(
    'target_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetIdMeta = const VerificationMeta(
    'targetId',
  );
  @override
  late final GeneratedColumn<String> targetId = GeneratedColumn<String>(
    'target_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  @override
  late final GeneratedColumn<int> count = GeneratedColumn<int>(
    'count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [word, targetKind, targetId, count];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'word_stats';
  @override
  VerificationContext validateIntegrity(
    Insertable<WordStat> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('word')) {
      context.handle(
        _wordMeta,
        word.isAcceptableOrUnknown(data['word']!, _wordMeta),
      );
    } else if (isInserting) {
      context.missing(_wordMeta);
    }
    if (data.containsKey('target_kind')) {
      context.handle(
        _targetKindMeta,
        targetKind.isAcceptableOrUnknown(data['target_kind']!, _targetKindMeta),
      );
    } else if (isInserting) {
      context.missing(_targetKindMeta);
    }
    if (data.containsKey('target_id')) {
      context.handle(
        _targetIdMeta,
        targetId.isAcceptableOrUnknown(data['target_id']!, _targetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_targetIdMeta);
    }
    if (data.containsKey('count')) {
      context.handle(
        _countMeta,
        count.isAcceptableOrUnknown(data['count']!, _countMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {word, targetKind, targetId};
  @override
  WordStat map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WordStat(
      word: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}word'],
      )!,
      targetKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_kind'],
      )!,
      targetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_id'],
      )!,
      count: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}count'],
      )!,
    );
  }

  @override
  $WordStatsTable createAlias(String alias) {
    return $WordStatsTable(attachedDatabase, alias);
  }
}

class WordStat extends DataClass implements Insertable<WordStat> {
  final String word;
  final String targetKind;
  final String targetId;
  final int count;
  const WordStat({
    required this.word,
    required this.targetKind,
    required this.targetId,
    required this.count,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['word'] = Variable<String>(word);
    map['target_kind'] = Variable<String>(targetKind);
    map['target_id'] = Variable<String>(targetId);
    map['count'] = Variable<int>(count);
    return map;
  }

  WordStatsCompanion toCompanion(bool nullToAbsent) {
    return WordStatsCompanion(
      word: Value(word),
      targetKind: Value(targetKind),
      targetId: Value(targetId),
      count: Value(count),
    );
  }

  factory WordStat.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WordStat(
      word: serializer.fromJson<String>(json['word']),
      targetKind: serializer.fromJson<String>(json['targetKind']),
      targetId: serializer.fromJson<String>(json['targetId']),
      count: serializer.fromJson<int>(json['count']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'word': serializer.toJson<String>(word),
      'targetKind': serializer.toJson<String>(targetKind),
      'targetId': serializer.toJson<String>(targetId),
      'count': serializer.toJson<int>(count),
    };
  }

  WordStat copyWith({
    String? word,
    String? targetKind,
    String? targetId,
    int? count,
  }) => WordStat(
    word: word ?? this.word,
    targetKind: targetKind ?? this.targetKind,
    targetId: targetId ?? this.targetId,
    count: count ?? this.count,
  );
  WordStat copyWithCompanion(WordStatsCompanion data) {
    return WordStat(
      word: data.word.present ? data.word.value : this.word,
      targetKind: data.targetKind.present
          ? data.targetKind.value
          : this.targetKind,
      targetId: data.targetId.present ? data.targetId.value : this.targetId,
      count: data.count.present ? data.count.value : this.count,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WordStat(')
          ..write('word: $word, ')
          ..write('targetKind: $targetKind, ')
          ..write('targetId: $targetId, ')
          ..write('count: $count')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(word, targetKind, targetId, count);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WordStat &&
          other.word == this.word &&
          other.targetKind == this.targetKind &&
          other.targetId == this.targetId &&
          other.count == this.count);
}

class WordStatsCompanion extends UpdateCompanion<WordStat> {
  final Value<String> word;
  final Value<String> targetKind;
  final Value<String> targetId;
  final Value<int> count;
  final Value<int> rowid;
  const WordStatsCompanion({
    this.word = const Value.absent(),
    this.targetKind = const Value.absent(),
    this.targetId = const Value.absent(),
    this.count = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WordStatsCompanion.insert({
    required String word,
    required String targetKind,
    required String targetId,
    this.count = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : word = Value(word),
       targetKind = Value(targetKind),
       targetId = Value(targetId);
  static Insertable<WordStat> custom({
    Expression<String>? word,
    Expression<String>? targetKind,
    Expression<String>? targetId,
    Expression<int>? count,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (word != null) 'word': word,
      if (targetKind != null) 'target_kind': targetKind,
      if (targetId != null) 'target_id': targetId,
      if (count != null) 'count': count,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WordStatsCompanion copyWith({
    Value<String>? word,
    Value<String>? targetKind,
    Value<String>? targetId,
    Value<int>? count,
    Value<int>? rowid,
  }) {
    return WordStatsCompanion(
      word: word ?? this.word,
      targetKind: targetKind ?? this.targetKind,
      targetId: targetId ?? this.targetId,
      count: count ?? this.count,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (word.present) {
      map['word'] = Variable<String>(word.value);
    }
    if (targetKind.present) {
      map['target_kind'] = Variable<String>(targetKind.value);
    }
    if (targetId.present) {
      map['target_id'] = Variable<String>(targetId.value);
    }
    if (count.present) {
      map['count'] = Variable<int>(count.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordStatsCompanion(')
          ..write('word: $word, ')
          ..write('targetKind: $targetKind, ')
          ..write('targetId: $targetId, ')
          ..write('count: $count, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CorrectionsTable extends Corrections
    with TableInfo<$CorrectionsTable, Correction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CorrectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromFolderIdMeta = const VerificationMeta(
    'fromFolderId',
  );
  @override
  late final GeneratedColumn<String> fromFolderId = GeneratedColumn<String>(
    'from_folder_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _toFolderIdMeta = const VerificationMeta(
    'toFolderId',
  );
  @override
  late final GeneratedColumn<String> toFolderId = GeneratedColumn<String>(
    'to_folder_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    itemId,
    fromFolderId,
    toFolderId,
    at,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'corrections';
  @override
  VerificationContext validateIntegrity(
    Insertable<Correction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('from_folder_id')) {
      context.handle(
        _fromFolderIdMeta,
        fromFolderId.isAcceptableOrUnknown(
          data['from_folder_id']!,
          _fromFolderIdMeta,
        ),
      );
    }
    if (data.containsKey('to_folder_id')) {
      context.handle(
        _toFolderIdMeta,
        toFolderId.isAcceptableOrUnknown(
          data['to_folder_id']!,
          _toFolderIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_toFolderIdMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Correction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Correction(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      fromFolderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_folder_id'],
      ),
      toFolderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_folder_id'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
    );
  }

  @override
  $CorrectionsTable createAlias(String alias) {
    return $CorrectionsTable(attachedDatabase, alias);
  }
}

class Correction extends DataClass implements Insertable<Correction> {
  final String id;
  final String itemId;
  final String? fromFolderId;
  final String toFolderId;
  final DateTime at;
  const Correction({
    required this.id,
    required this.itemId,
    this.fromFolderId,
    required this.toFolderId,
    required this.at,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['item_id'] = Variable<String>(itemId);
    if (!nullToAbsent || fromFolderId != null) {
      map['from_folder_id'] = Variable<String>(fromFolderId);
    }
    map['to_folder_id'] = Variable<String>(toFolderId);
    map['at'] = Variable<DateTime>(at);
    return map;
  }

  CorrectionsCompanion toCompanion(bool nullToAbsent) {
    return CorrectionsCompanion(
      id: Value(id),
      itemId: Value(itemId),
      fromFolderId: fromFolderId == null && nullToAbsent
          ? const Value.absent()
          : Value(fromFolderId),
      toFolderId: Value(toFolderId),
      at: Value(at),
    );
  }

  factory Correction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Correction(
      id: serializer.fromJson<String>(json['id']),
      itemId: serializer.fromJson<String>(json['itemId']),
      fromFolderId: serializer.fromJson<String?>(json['fromFolderId']),
      toFolderId: serializer.fromJson<String>(json['toFolderId']),
      at: serializer.fromJson<DateTime>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'itemId': serializer.toJson<String>(itemId),
      'fromFolderId': serializer.toJson<String?>(fromFolderId),
      'toFolderId': serializer.toJson<String>(toFolderId),
      'at': serializer.toJson<DateTime>(at),
    };
  }

  Correction copyWith({
    String? id,
    String? itemId,
    Value<String?> fromFolderId = const Value.absent(),
    String? toFolderId,
    DateTime? at,
  }) => Correction(
    id: id ?? this.id,
    itemId: itemId ?? this.itemId,
    fromFolderId: fromFolderId.present ? fromFolderId.value : this.fromFolderId,
    toFolderId: toFolderId ?? this.toFolderId,
    at: at ?? this.at,
  );
  Correction copyWithCompanion(CorrectionsCompanion data) {
    return Correction(
      id: data.id.present ? data.id.value : this.id,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      fromFolderId: data.fromFolderId.present
          ? data.fromFolderId.value
          : this.fromFolderId,
      toFolderId: data.toFolderId.present
          ? data.toFolderId.value
          : this.toFolderId,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Correction(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('fromFolderId: $fromFolderId, ')
          ..write('toFolderId: $toFolderId, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, itemId, fromFolderId, toFolderId, at);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Correction &&
          other.id == this.id &&
          other.itemId == this.itemId &&
          other.fromFolderId == this.fromFolderId &&
          other.toFolderId == this.toFolderId &&
          other.at == this.at);
}

class CorrectionsCompanion extends UpdateCompanion<Correction> {
  final Value<String> id;
  final Value<String> itemId;
  final Value<String?> fromFolderId;
  final Value<String> toFolderId;
  final Value<DateTime> at;
  final Value<int> rowid;
  const CorrectionsCompanion({
    this.id = const Value.absent(),
    this.itemId = const Value.absent(),
    this.fromFolderId = const Value.absent(),
    this.toFolderId = const Value.absent(),
    this.at = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CorrectionsCompanion.insert({
    required String id,
    required String itemId,
    this.fromFolderId = const Value.absent(),
    required String toFolderId,
    required DateTime at,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       itemId = Value(itemId),
       toFolderId = Value(toFolderId),
       at = Value(at);
  static Insertable<Correction> custom({
    Expression<String>? id,
    Expression<String>? itemId,
    Expression<String>? fromFolderId,
    Expression<String>? toFolderId,
    Expression<DateTime>? at,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemId != null) 'item_id': itemId,
      if (fromFolderId != null) 'from_folder_id': fromFolderId,
      if (toFolderId != null) 'to_folder_id': toFolderId,
      if (at != null) 'at': at,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CorrectionsCompanion copyWith({
    Value<String>? id,
    Value<String>? itemId,
    Value<String?>? fromFolderId,
    Value<String>? toFolderId,
    Value<DateTime>? at,
    Value<int>? rowid,
  }) {
    return CorrectionsCompanion(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      fromFolderId: fromFolderId ?? this.fromFolderId,
      toFolderId: toFolderId ?? this.toFolderId,
      at: at ?? this.at,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (fromFolderId.present) {
      map['from_folder_id'] = Variable<String>(fromFolderId.value);
    }
    if (toFolderId.present) {
      map['to_folder_id'] = Variable<String>(toFolderId.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CorrectionsCompanion(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('fromFolderId: $fromFolderId, ')
          ..write('toFolderId: $toFolderId, ')
          ..write('at: $at, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CanvasPositionsTable extends CanvasPositions
    with TableInfo<$CanvasPositionsTable, CanvasPosition> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CanvasPositionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _folderIdMeta = const VerificationMeta(
    'folderId',
  );
  @override
  late final GeneratedColumn<String> folderId = GeneratedColumn<String>(
    'folder_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _xMeta = const VerificationMeta('x');
  @override
  late final GeneratedColumn<double> x = GeneratedColumn<double>(
    'x',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _yMeta = const VerificationMeta('y');
  @override
  late final GeneratedColumn<double> y = GeneratedColumn<double>(
    'y',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<double> width = GeneratedColumn<double>(
    'width',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [folderId, itemId, x, y, width];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'canvas_positions';
  @override
  VerificationContext validateIntegrity(
    Insertable<CanvasPosition> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('folder_id')) {
      context.handle(
        _folderIdMeta,
        folderId.isAcceptableOrUnknown(data['folder_id']!, _folderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_folderIdMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('x')) {
      context.handle(_xMeta, x.isAcceptableOrUnknown(data['x']!, _xMeta));
    } else if (isInserting) {
      context.missing(_xMeta);
    }
    if (data.containsKey('y')) {
      context.handle(_yMeta, y.isAcceptableOrUnknown(data['y']!, _yMeta));
    } else if (isInserting) {
      context.missing(_yMeta);
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    } else if (isInserting) {
      context.missing(_widthMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {folderId, itemId};
  @override
  CanvasPosition map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CanvasPosition(
      folderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder_id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      x: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}x'],
      )!,
      y: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}y'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}width'],
      )!,
    );
  }

  @override
  $CanvasPositionsTable createAlias(String alias) {
    return $CanvasPositionsTable(attachedDatabase, alias);
  }
}

class CanvasPosition extends DataClass implements Insertable<CanvasPosition> {
  final String folderId;
  final String itemId;
  final double x;
  final double y;
  final double width;
  const CanvasPosition({
    required this.folderId,
    required this.itemId,
    required this.x,
    required this.y,
    required this.width,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['folder_id'] = Variable<String>(folderId);
    map['item_id'] = Variable<String>(itemId);
    map['x'] = Variable<double>(x);
    map['y'] = Variable<double>(y);
    map['width'] = Variable<double>(width);
    return map;
  }

  CanvasPositionsCompanion toCompanion(bool nullToAbsent) {
    return CanvasPositionsCompanion(
      folderId: Value(folderId),
      itemId: Value(itemId),
      x: Value(x),
      y: Value(y),
      width: Value(width),
    );
  }

  factory CanvasPosition.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CanvasPosition(
      folderId: serializer.fromJson<String>(json['folderId']),
      itemId: serializer.fromJson<String>(json['itemId']),
      x: serializer.fromJson<double>(json['x']),
      y: serializer.fromJson<double>(json['y']),
      width: serializer.fromJson<double>(json['width']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'folderId': serializer.toJson<String>(folderId),
      'itemId': serializer.toJson<String>(itemId),
      'x': serializer.toJson<double>(x),
      'y': serializer.toJson<double>(y),
      'width': serializer.toJson<double>(width),
    };
  }

  CanvasPosition copyWith({
    String? folderId,
    String? itemId,
    double? x,
    double? y,
    double? width,
  }) => CanvasPosition(
    folderId: folderId ?? this.folderId,
    itemId: itemId ?? this.itemId,
    x: x ?? this.x,
    y: y ?? this.y,
    width: width ?? this.width,
  );
  CanvasPosition copyWithCompanion(CanvasPositionsCompanion data) {
    return CanvasPosition(
      folderId: data.folderId.present ? data.folderId.value : this.folderId,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      x: data.x.present ? data.x.value : this.x,
      y: data.y.present ? data.y.value : this.y,
      width: data.width.present ? data.width.value : this.width,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CanvasPosition(')
          ..write('folderId: $folderId, ')
          ..write('itemId: $itemId, ')
          ..write('x: $x, ')
          ..write('y: $y, ')
          ..write('width: $width')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(folderId, itemId, x, y, width);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CanvasPosition &&
          other.folderId == this.folderId &&
          other.itemId == this.itemId &&
          other.x == this.x &&
          other.y == this.y &&
          other.width == this.width);
}

class CanvasPositionsCompanion extends UpdateCompanion<CanvasPosition> {
  final Value<String> folderId;
  final Value<String> itemId;
  final Value<double> x;
  final Value<double> y;
  final Value<double> width;
  final Value<int> rowid;
  const CanvasPositionsCompanion({
    this.folderId = const Value.absent(),
    this.itemId = const Value.absent(),
    this.x = const Value.absent(),
    this.y = const Value.absent(),
    this.width = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CanvasPositionsCompanion.insert({
    required String folderId,
    required String itemId,
    required double x,
    required double y,
    required double width,
    this.rowid = const Value.absent(),
  }) : folderId = Value(folderId),
       itemId = Value(itemId),
       x = Value(x),
       y = Value(y),
       width = Value(width);
  static Insertable<CanvasPosition> custom({
    Expression<String>? folderId,
    Expression<String>? itemId,
    Expression<double>? x,
    Expression<double>? y,
    Expression<double>? width,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (folderId != null) 'folder_id': folderId,
      if (itemId != null) 'item_id': itemId,
      if (x != null) 'x': x,
      if (y != null) 'y': y,
      if (width != null) 'width': width,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CanvasPositionsCompanion copyWith({
    Value<String>? folderId,
    Value<String>? itemId,
    Value<double>? x,
    Value<double>? y,
    Value<double>? width,
    Value<int>? rowid,
  }) {
    return CanvasPositionsCompanion(
      folderId: folderId ?? this.folderId,
      itemId: itemId ?? this.itemId,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (folderId.present) {
      map['folder_id'] = Variable<String>(folderId.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (x.present) {
      map['x'] = Variable<double>(x.value);
    }
    if (y.present) {
      map['y'] = Variable<double>(y.value);
    }
    if (width.present) {
      map['width'] = Variable<double>(width.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CanvasPositionsCompanion(')
          ..write('folderId: $folderId, ')
          ..write('itemId: $itemId, ')
          ..write('x: $x, ')
          ..write('y: $y, ')
          ..write('width: $width, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VaultQueueTable extends VaultQueue
    with TableInfo<$VaultQueueTable, VaultQueueData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VaultQueueTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<String> target = GeneratedColumn<String>(
    'target',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _claimedUntilMeta = const VerificationMeta(
    'claimedUntil',
  );
  @override
  late final GeneratedColumn<int> claimedUntil = GeneratedColumn<int>(
    'claimed_until',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [target, version, claimedUntil];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vault_queue';
  @override
  VerificationContext validateIntegrity(
    Insertable<VaultQueueData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('claimed_until')) {
      context.handle(
        _claimedUntilMeta,
        claimedUntil.isAcceptableOrUnknown(
          data['claimed_until']!,
          _claimedUntilMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {target};
  @override
  VaultQueueData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VaultQueueData(
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      claimedUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}claimed_until'],
      ),
    );
  }

  @override
  $VaultQueueTable createAlias(String alias) {
    return $VaultQueueTable(attachedDatabase, alias);
  }
}

class VaultQueueData extends DataClass implements Insertable<VaultQueueData> {
  final String target;

  /// Растёт с каждой новой просьбой: писатель снимает задачу, только если
  /// за время записи новой просьбы не пришло.
  final int version;

  /// До какого времени задача занята, миллисекунды от 1970 года.
  final int? claimedUntil;
  const VaultQueueData({
    required this.target,
    required this.version,
    this.claimedUntil,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['target'] = Variable<String>(target);
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || claimedUntil != null) {
      map['claimed_until'] = Variable<int>(claimedUntil);
    }
    return map;
  }

  VaultQueueCompanion toCompanion(bool nullToAbsent) {
    return VaultQueueCompanion(
      target: Value(target),
      version: Value(version),
      claimedUntil: claimedUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(claimedUntil),
    );
  }

  factory VaultQueueData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VaultQueueData(
      target: serializer.fromJson<String>(json['target']),
      version: serializer.fromJson<int>(json['version']),
      claimedUntil: serializer.fromJson<int?>(json['claimedUntil']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'target': serializer.toJson<String>(target),
      'version': serializer.toJson<int>(version),
      'claimedUntil': serializer.toJson<int?>(claimedUntil),
    };
  }

  VaultQueueData copyWith({
    String? target,
    int? version,
    Value<int?> claimedUntil = const Value.absent(),
  }) => VaultQueueData(
    target: target ?? this.target,
    version: version ?? this.version,
    claimedUntil: claimedUntil.present ? claimedUntil.value : this.claimedUntil,
  );
  VaultQueueData copyWithCompanion(VaultQueueCompanion data) {
    return VaultQueueData(
      target: data.target.present ? data.target.value : this.target,
      version: data.version.present ? data.version.value : this.version,
      claimedUntil: data.claimedUntil.present
          ? data.claimedUntil.value
          : this.claimedUntil,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VaultQueueData(')
          ..write('target: $target, ')
          ..write('version: $version, ')
          ..write('claimedUntil: $claimedUntil')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(target, version, claimedUntil);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VaultQueueData &&
          other.target == this.target &&
          other.version == this.version &&
          other.claimedUntil == this.claimedUntil);
}

class VaultQueueCompanion extends UpdateCompanion<VaultQueueData> {
  final Value<String> target;
  final Value<int> version;
  final Value<int?> claimedUntil;
  final Value<int> rowid;
  const VaultQueueCompanion({
    this.target = const Value.absent(),
    this.version = const Value.absent(),
    this.claimedUntil = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VaultQueueCompanion.insert({
    required String target,
    this.version = const Value.absent(),
    this.claimedUntil = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : target = Value(target);
  static Insertable<VaultQueueData> custom({
    Expression<String>? target,
    Expression<int>? version,
    Expression<int>? claimedUntil,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (target != null) 'target': target,
      if (version != null) 'version': version,
      if (claimedUntil != null) 'claimed_until': claimedUntil,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VaultQueueCompanion copyWith({
    Value<String>? target,
    Value<int>? version,
    Value<int?>? claimedUntil,
    Value<int>? rowid,
  }) {
    return VaultQueueCompanion(
      target: target ?? this.target,
      version: version ?? this.version,
      claimedUntil: claimedUntil ?? this.claimedUntil,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (target.present) {
      map['target'] = Variable<String>(target.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (claimedUntil.present) {
      map['claimed_until'] = Variable<int>(claimedUntil.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VaultQueueCompanion(')
          ..write('target: $target, ')
          ..write('version: $version, ')
          ..write('claimedUntil: $claimedUntil, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VaultFilesTable extends VaultFiles
    with TableInfo<$VaultFilesTable, VaultFile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VaultFilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedMeta = const VerificationMeta(
    'modified',
  );
  @override
  late final GeneratedColumn<int> modified = GeneratedColumn<int>(
    'modified',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeMeta = const VerificationMeta('size');
  @override
  late final GeneratedColumn<int> size = GeneratedColumn<int>(
    'size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [itemId, path, modified, size];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vault_files';
  @override
  VerificationContext validateIntegrity(
    Insertable<VaultFile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('modified')) {
      context.handle(
        _modifiedMeta,
        modified.isAcceptableOrUnknown(data['modified']!, _modifiedMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedMeta);
    }
    if (data.containsKey('size')) {
      context.handle(
        _sizeMeta,
        size.isAcceptableOrUnknown(data['size']!, _sizeMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemId};
  @override
  VaultFile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VaultFile(
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      modified: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}modified'],
      )!,
      size: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size'],
      )!,
    );
  }

  @override
  $VaultFilesTable createAlias(String alias) {
    return $VaultFilesTable(attachedDatabase, alias);
  }
}

class VaultFile extends DataClass implements Insertable<VaultFile> {
  final String itemId;

  /// Путь `.md` от корня хранилища.
  final String path;

  /// Время изменения файла, миллисекунды от 1970 года.
  final int modified;
  final int size;
  const VaultFile({
    required this.itemId,
    required this.path,
    required this.modified,
    required this.size,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_id'] = Variable<String>(itemId);
    map['path'] = Variable<String>(path);
    map['modified'] = Variable<int>(modified);
    map['size'] = Variable<int>(size);
    return map;
  }

  VaultFilesCompanion toCompanion(bool nullToAbsent) {
    return VaultFilesCompanion(
      itemId: Value(itemId),
      path: Value(path),
      modified: Value(modified),
      size: Value(size),
    );
  }

  factory VaultFile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VaultFile(
      itemId: serializer.fromJson<String>(json['itemId']),
      path: serializer.fromJson<String>(json['path']),
      modified: serializer.fromJson<int>(json['modified']),
      size: serializer.fromJson<int>(json['size']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemId': serializer.toJson<String>(itemId),
      'path': serializer.toJson<String>(path),
      'modified': serializer.toJson<int>(modified),
      'size': serializer.toJson<int>(size),
    };
  }

  VaultFile copyWith({
    String? itemId,
    String? path,
    int? modified,
    int? size,
  }) => VaultFile(
    itemId: itemId ?? this.itemId,
    path: path ?? this.path,
    modified: modified ?? this.modified,
    size: size ?? this.size,
  );
  VaultFile copyWithCompanion(VaultFilesCompanion data) {
    return VaultFile(
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      path: data.path.present ? data.path.value : this.path,
      modified: data.modified.present ? data.modified.value : this.modified,
      size: data.size.present ? data.size.value : this.size,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VaultFile(')
          ..write('itemId: $itemId, ')
          ..write('path: $path, ')
          ..write('modified: $modified, ')
          ..write('size: $size')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(itemId, path, modified, size);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VaultFile &&
          other.itemId == this.itemId &&
          other.path == this.path &&
          other.modified == this.modified &&
          other.size == this.size);
}

class VaultFilesCompanion extends UpdateCompanion<VaultFile> {
  final Value<String> itemId;
  final Value<String> path;
  final Value<int> modified;
  final Value<int> size;
  final Value<int> rowid;
  const VaultFilesCompanion({
    this.itemId = const Value.absent(),
    this.path = const Value.absent(),
    this.modified = const Value.absent(),
    this.size = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VaultFilesCompanion.insert({
    required String itemId,
    required String path,
    required int modified,
    required int size,
    this.rowid = const Value.absent(),
  }) : itemId = Value(itemId),
       path = Value(path),
       modified = Value(modified),
       size = Value(size);
  static Insertable<VaultFile> custom({
    Expression<String>? itemId,
    Expression<String>? path,
    Expression<int>? modified,
    Expression<int>? size,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemId != null) 'item_id': itemId,
      if (path != null) 'path': path,
      if (modified != null) 'modified': modified,
      if (size != null) 'size': size,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VaultFilesCompanion copyWith({
    Value<String>? itemId,
    Value<String>? path,
    Value<int>? modified,
    Value<int>? size,
    Value<int>? rowid,
  }) {
    return VaultFilesCompanion(
      itemId: itemId ?? this.itemId,
      path: path ?? this.path,
      modified: modified ?? this.modified,
      size: size ?? this.size,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (modified.present) {
      map['modified'] = Variable<int>(modified.value);
    }
    if (size.present) {
      map['size'] = Variable<int>(size.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VaultFilesCompanion(')
          ..write('itemId: $itemId, ')
          ..write('path: $path, ')
          ..write('modified: $modified, ')
          ..write('size: $size, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VaultFlagsTable extends VaultFlags
    with TableInfo<$VaultFlagsTable, VaultFlag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VaultFlagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [name, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vault_flags';
  @override
  VerificationContext validateIntegrity(
    Insertable<VaultFlag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  VaultFlag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VaultFlag(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      ),
    );
  }

  @override
  $VaultFlagsTable createAlias(String alias) {
    return $VaultFlagsTable(attachedDatabase, alias);
  }
}

class VaultFlag extends DataClass implements Insertable<VaultFlag> {
  final String name;
  final String? value;
  const VaultFlag({required this.name, this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || value != null) {
      map['value'] = Variable<String>(value);
    }
    return map;
  }

  VaultFlagsCompanion toCompanion(bool nullToAbsent) {
    return VaultFlagsCompanion(
      name: Value(name),
      value: value == null && nullToAbsent
          ? const Value.absent()
          : Value(value),
    );
  }

  factory VaultFlag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VaultFlag(
      name: serializer.fromJson<String>(json['name']),
      value: serializer.fromJson<String?>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'value': serializer.toJson<String?>(value),
    };
  }

  VaultFlag copyWith({
    String? name,
    Value<String?> value = const Value.absent(),
  }) => VaultFlag(
    name: name ?? this.name,
    value: value.present ? value.value : this.value,
  );
  VaultFlag copyWithCompanion(VaultFlagsCompanion data) {
    return VaultFlag(
      name: data.name.present ? data.name.value : this.name,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VaultFlag(')
          ..write('name: $name, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VaultFlag &&
          other.name == this.name &&
          other.value == this.value);
}

class VaultFlagsCompanion extends UpdateCompanion<VaultFlag> {
  final Value<String> name;
  final Value<String?> value;
  final Value<int> rowid;
  const VaultFlagsCompanion({
    this.name = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VaultFlagsCompanion.insert({
    required String name,
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name);
  static Insertable<VaultFlag> custom({
    Expression<String>? name,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VaultFlagsCompanion copyWith({
    Value<String>? name,
    Value<String?>? value,
    Value<int>? rowid,
  }) {
    return VaultFlagsCompanion(
      name: name ?? this.name,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VaultFlagsCompanion(')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlacesTable extends Places with TableInfo<$PlacesTable, Place> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlacesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PlaceKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PlaceKind>($PlacesTable.$converterkind);
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _radiusMeta = const VerificationMeta('radius');
  @override
  late final GeneratedColumn<int> radius = GeneratedColumn<int>(
    'radius',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(150),
  );
  static const VerificationMeta _wifiMeta = const VerificationMeta('wifi');
  @override
  late final GeneratedColumn<String> wifi = GeneratedColumn<String>(
    'wifi',
    aliasedName,
    true,
    type: DriftSqlType.string,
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
    kind,
    label,
    icon,
    name,
    latitude,
    longitude,
    radius,
    wifi,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'places';
  @override
  VerificationContext validateIntegrity(
    Insertable<Place> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('radius')) {
      context.handle(
        _radiusMeta,
        radius.isAcceptableOrUnknown(data['radius']!, _radiusMeta),
      );
    }
    if (data.containsKey('wifi')) {
      context.handle(
        _wifiMeta,
        wifi.isAcceptableOrUnknown(data['wifi']!, _wifiMeta),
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
  Place map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Place(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: $PlacesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      ),
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      radius: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}radius'],
      )!,
      wifi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wifi'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PlacesTable createAlias(String alias) {
    return $PlacesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PlaceKind, String, String> $converterkind =
      const EnumNameConverter<PlaceKind>(PlaceKind.values);
}

class Place extends DataClass implements Insertable<Place> {
  final String id;
  final PlaceKind kind;

  /// Свой вид места (v17): «Курсы», «Бассейн» — вид, которого нет среди готовых; тогда [kind] — other.
  final String? label;

  /// Значок своего вида (v17), имя Material Symbols; пусто — значок готового вида.
  final String? icon;

  /// «Дом», «Linella на Ботанике» — что человек увидит в уведомлении.
  final String name;
  final double latitude;
  final double longitude;

  /// Круг срабатывания, метры: у телефонного GPS разброс около 150.
  final int radius;

  /// Имя сети Wi-Fi дома или на работе, если его удалось прочитать.
  final String? wifi;
  final DateTime createdAt;
  const Place({
    required this.id,
    required this.kind,
    this.label,
    this.icon,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.radius,
    this.wifi,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['kind'] = Variable<String>($PlacesTable.$converterkind.toSql(kind));
    }
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    if (!nullToAbsent || icon != null) {
      map['icon'] = Variable<String>(icon);
    }
    map['name'] = Variable<String>(name);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['radius'] = Variable<int>(radius);
    if (!nullToAbsent || wifi != null) {
      map['wifi'] = Variable<String>(wifi);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PlacesCompanion toCompanion(bool nullToAbsent) {
    return PlacesCompanion(
      id: Value(id),
      kind: Value(kind),
      label: label == null && nullToAbsent
          ? const Value.absent()
          : Value(label),
      icon: icon == null && nullToAbsent ? const Value.absent() : Value(icon),
      name: Value(name),
      latitude: Value(latitude),
      longitude: Value(longitude),
      radius: Value(radius),
      wifi: wifi == null && nullToAbsent ? const Value.absent() : Value(wifi),
      createdAt: Value(createdAt),
    );
  }

  factory Place.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Place(
      id: serializer.fromJson<String>(json['id']),
      kind: $PlacesTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      label: serializer.fromJson<String?>(json['label']),
      icon: serializer.fromJson<String?>(json['icon']),
      name: serializer.fromJson<String>(json['name']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      radius: serializer.fromJson<int>(json['radius']),
      wifi: serializer.fromJson<String?>(json['wifi']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(
        $PlacesTable.$converterkind.toJson(kind),
      ),
      'label': serializer.toJson<String?>(label),
      'icon': serializer.toJson<String?>(icon),
      'name': serializer.toJson<String>(name),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'radius': serializer.toJson<int>(radius),
      'wifi': serializer.toJson<String?>(wifi),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Place copyWith({
    String? id,
    PlaceKind? kind,
    Value<String?> label = const Value.absent(),
    Value<String?> icon = const Value.absent(),
    String? name,
    double? latitude,
    double? longitude,
    int? radius,
    Value<String?> wifi = const Value.absent(),
    DateTime? createdAt,
  }) => Place(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    label: label.present ? label.value : this.label,
    icon: icon.present ? icon.value : this.icon,
    name: name ?? this.name,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    radius: radius ?? this.radius,
    wifi: wifi.present ? wifi.value : this.wifi,
    createdAt: createdAt ?? this.createdAt,
  );
  Place copyWithCompanion(PlacesCompanion data) {
    return Place(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      label: data.label.present ? data.label.value : this.label,
      icon: data.icon.present ? data.icon.value : this.icon,
      name: data.name.present ? data.name.value : this.name,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      radius: data.radius.present ? data.radius.value : this.radius,
      wifi: data.wifi.present ? data.wifi.value : this.wifi,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Place(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('label: $label, ')
          ..write('icon: $icon, ')
          ..write('name: $name, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('radius: $radius, ')
          ..write('wifi: $wifi, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    label,
    icon,
    name,
    latitude,
    longitude,
    radius,
    wifi,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Place &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.label == this.label &&
          other.icon == this.icon &&
          other.name == this.name &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.radius == this.radius &&
          other.wifi == this.wifi &&
          other.createdAt == this.createdAt);
}

class PlacesCompanion extends UpdateCompanion<Place> {
  final Value<String> id;
  final Value<PlaceKind> kind;
  final Value<String?> label;
  final Value<String?> icon;
  final Value<String> name;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<int> radius;
  final Value<String?> wifi;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PlacesCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.label = const Value.absent(),
    this.icon = const Value.absent(),
    this.name = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.radius = const Value.absent(),
    this.wifi = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlacesCompanion.insert({
    required String id,
    required PlaceKind kind,
    this.label = const Value.absent(),
    this.icon = const Value.absent(),
    required String name,
    required double latitude,
    required double longitude,
    this.radius = const Value.absent(),
    this.wifi = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       name = Value(name),
       latitude = Value(latitude),
       longitude = Value(longitude),
       createdAt = Value(createdAt);
  static Insertable<Place> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? label,
    Expression<String>? icon,
    Expression<String>? name,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<int>? radius,
    Expression<String>? wifi,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (label != null) 'label': label,
      if (icon != null) 'icon': icon,
      if (name != null) 'name': name,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (radius != null) 'radius': radius,
      if (wifi != null) 'wifi': wifi,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlacesCompanion copyWith({
    Value<String>? id,
    Value<PlaceKind>? kind,
    Value<String?>? label,
    Value<String?>? icon,
    Value<String>? name,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<int>? radius,
    Value<String?>? wifi,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return PlacesCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      label: label ?? this.label,
      icon: icon ?? this.icon,
      name: name ?? this.name,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radius: radius ?? this.radius,
      wifi: wifi ?? this.wifi,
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
    if (kind.present) {
      map['kind'] = Variable<String>(
        $PlacesTable.$converterkind.toSql(kind.value),
      );
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (radius.present) {
      map['radius'] = Variable<int>(radius.value);
    }
    if (wifi.present) {
      map['wifi'] = Variable<String>(wifi.value);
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
    return (StringBuffer('PlacesCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('label: $label, ')
          ..write('icon: $icon, ')
          ..write('name: $name, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('radius: $radius, ')
          ..write('wifi: $wifi, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HighlightsTable extends Highlights
    with TableInfo<$HighlightsTable, Highlight> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HighlightsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quoteMeta = const VerificationMeta('quote');
  @override
  late final GeneratedColumn<String> quote = GeneratedColumn<String>(
    'quote',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
    itemId,
    quote,
    note,
    position,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'highlights';
  @override
  VerificationContext validateIntegrity(
    Insertable<Highlight> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('quote')) {
      context.handle(
        _quoteMeta,
        quote.isAcceptableOrUnknown(data['quote']!, _quoteMeta),
      );
    } else if (isInserting) {
      context.missing(_quoteMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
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
  Highlight map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Highlight(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      quote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quote'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $HighlightsTable createAlias(String alias) {
    return $HighlightsTable(attachedDatabase, alias);
  }
}

class Highlight extends DataClass implements Insertable<Highlight> {
  final String id;
  final String itemId;

  /// Сам выделенный текст: по нему цитата находится в статье, даже если разбор улучшат.
  final String quote;
  final String? note;

  /// Где цитата в тексте статьи, знаков от начала: порядок в списке.
  final int position;
  final DateTime createdAt;
  const Highlight({
    required this.id,
    required this.itemId,
    required this.quote,
    this.note,
    required this.position,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['item_id'] = Variable<String>(itemId);
    map['quote'] = Variable<String>(quote);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['position'] = Variable<int>(position);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  HighlightsCompanion toCompanion(bool nullToAbsent) {
    return HighlightsCompanion(
      id: Value(id),
      itemId: Value(itemId),
      quote: Value(quote),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      position: Value(position),
      createdAt: Value(createdAt),
    );
  }

  factory Highlight.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Highlight(
      id: serializer.fromJson<String>(json['id']),
      itemId: serializer.fromJson<String>(json['itemId']),
      quote: serializer.fromJson<String>(json['quote']),
      note: serializer.fromJson<String?>(json['note']),
      position: serializer.fromJson<int>(json['position']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'itemId': serializer.toJson<String>(itemId),
      'quote': serializer.toJson<String>(quote),
      'note': serializer.toJson<String?>(note),
      'position': serializer.toJson<int>(position),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Highlight copyWith({
    String? id,
    String? itemId,
    String? quote,
    Value<String?> note = const Value.absent(),
    int? position,
    DateTime? createdAt,
  }) => Highlight(
    id: id ?? this.id,
    itemId: itemId ?? this.itemId,
    quote: quote ?? this.quote,
    note: note.present ? note.value : this.note,
    position: position ?? this.position,
    createdAt: createdAt ?? this.createdAt,
  );
  Highlight copyWithCompanion(HighlightsCompanion data) {
    return Highlight(
      id: data.id.present ? data.id.value : this.id,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      quote: data.quote.present ? data.quote.value : this.quote,
      note: data.note.present ? data.note.value : this.note,
      position: data.position.present ? data.position.value : this.position,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Highlight(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('quote: $quote, ')
          ..write('note: $note, ')
          ..write('position: $position, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, itemId, quote, note, position, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Highlight &&
          other.id == this.id &&
          other.itemId == this.itemId &&
          other.quote == this.quote &&
          other.note == this.note &&
          other.position == this.position &&
          other.createdAt == this.createdAt);
}

class HighlightsCompanion extends UpdateCompanion<Highlight> {
  final Value<String> id;
  final Value<String> itemId;
  final Value<String> quote;
  final Value<String?> note;
  final Value<int> position;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const HighlightsCompanion({
    this.id = const Value.absent(),
    this.itemId = const Value.absent(),
    this.quote = const Value.absent(),
    this.note = const Value.absent(),
    this.position = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HighlightsCompanion.insert({
    required String id,
    required String itemId,
    required String quote,
    this.note = const Value.absent(),
    this.position = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       itemId = Value(itemId),
       quote = Value(quote),
       createdAt = Value(createdAt);
  static Insertable<Highlight> custom({
    Expression<String>? id,
    Expression<String>? itemId,
    Expression<String>? quote,
    Expression<String>? note,
    Expression<int>? position,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemId != null) 'item_id': itemId,
      if (quote != null) 'quote': quote,
      if (note != null) 'note': note,
      if (position != null) 'position': position,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HighlightsCompanion copyWith({
    Value<String>? id,
    Value<String>? itemId,
    Value<String>? quote,
    Value<String?>? note,
    Value<int>? position,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return HighlightsCompanion(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      quote: quote ?? this.quote,
      note: note ?? this.note,
      position: position ?? this.position,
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
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (quote.present) {
      map['quote'] = Variable<String>(quote.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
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
    return (StringBuffer('HighlightsCompanion(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('quote: $quote, ')
          ..write('note: $note, ')
          ..write('position: $position, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NoteVersionsTable extends NoteVersions
    with TableInfo<$NoteVersionsTable, NoteVersion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoteVersionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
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
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedAtMeta = const VerificationMeta(
    'savedAt',
  );
  @override
  late final GeneratedColumn<DateTime> savedAt = GeneratedColumn<DateTime>(
    'saved_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, itemId, title, body, savedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'note_versions';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteVersion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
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
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('saved_at')) {
      context.handle(
        _savedAtMeta,
        savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_savedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NoteVersion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteVersion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      savedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}saved_at'],
      )!,
    );
  }

  @override
  $NoteVersionsTable createAlias(String alias) {
    return $NoteVersionsTable(attachedDatabase, alias);
  }
}

class NoteVersion extends DataClass implements Insertable<NoteVersion> {
  final String id;
  final String itemId;
  final String title;
  final String body;

  /// Когда заметка была такой: время её прошлой правки.
  final DateTime savedAt;
  const NoteVersion({
    required this.id,
    required this.itemId,
    required this.title,
    required this.body,
    required this.savedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['item_id'] = Variable<String>(itemId);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    map['saved_at'] = Variable<DateTime>(savedAt);
    return map;
  }

  NoteVersionsCompanion toCompanion(bool nullToAbsent) {
    return NoteVersionsCompanion(
      id: Value(id),
      itemId: Value(itemId),
      title: Value(title),
      body: Value(body),
      savedAt: Value(savedAt),
    );
  }

  factory NoteVersion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteVersion(
      id: serializer.fromJson<String>(json['id']),
      itemId: serializer.fromJson<String>(json['itemId']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      savedAt: serializer.fromJson<DateTime>(json['savedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'itemId': serializer.toJson<String>(itemId),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'savedAt': serializer.toJson<DateTime>(savedAt),
    };
  }

  NoteVersion copyWith({
    String? id,
    String? itemId,
    String? title,
    String? body,
    DateTime? savedAt,
  }) => NoteVersion(
    id: id ?? this.id,
    itemId: itemId ?? this.itemId,
    title: title ?? this.title,
    body: body ?? this.body,
    savedAt: savedAt ?? this.savedAt,
  );
  NoteVersion copyWithCompanion(NoteVersionsCompanion data) {
    return NoteVersion(
      id: data.id.present ? data.id.value : this.id,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteVersion(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('savedAt: $savedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, itemId, title, body, savedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteVersion &&
          other.id == this.id &&
          other.itemId == this.itemId &&
          other.title == this.title &&
          other.body == this.body &&
          other.savedAt == this.savedAt);
}

class NoteVersionsCompanion extends UpdateCompanion<NoteVersion> {
  final Value<String> id;
  final Value<String> itemId;
  final Value<String> title;
  final Value<String> body;
  final Value<DateTime> savedAt;
  final Value<int> rowid;
  const NoteVersionsCompanion({
    this.id = const Value.absent(),
    this.itemId = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.savedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NoteVersionsCompanion.insert({
    required String id,
    required String itemId,
    required String title,
    required String body,
    required DateTime savedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       itemId = Value(itemId),
       title = Value(title),
       body = Value(body),
       savedAt = Value(savedAt);
  static Insertable<NoteVersion> custom({
    Expression<String>? id,
    Expression<String>? itemId,
    Expression<String>? title,
    Expression<String>? body,
    Expression<DateTime>? savedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (itemId != null) 'item_id': itemId,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (savedAt != null) 'saved_at': savedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NoteVersionsCompanion copyWith({
    Value<String>? id,
    Value<String>? itemId,
    Value<String>? title,
    Value<String>? body,
    Value<DateTime>? savedAt,
    Value<int>? rowid,
  }) {
    return NoteVersionsCompanion(
      id: id ?? this.id,
      itemId: itemId ?? this.itemId,
      title: title ?? this.title,
      body: body ?? this.body,
      savedAt: savedAt ?? this.savedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<DateTime>(savedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoteVersionsCompanion(')
          ..write('id: $id, ')
          ..write('itemId: $itemId, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('savedAt: $savedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SmartFoldersTable extends SmartFolders
    with TableInfo<$SmartFoldersTable, SmartFolder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SmartFoldersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _queryMeta = const VerificationMeta('query');
  @override
  late final GeneratedColumn<String> query = GeneratedColumn<String>(
    'query',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manage_search'),
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
    query,
    icon,
    color,
    sortOrder,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'smart_folders';
  @override
  VerificationContext validateIntegrity(
    Insertable<SmartFolder> instance, {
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
    if (data.containsKey('query')) {
      context.handle(
        _queryMeta,
        query.isAcceptableOrUnknown(data['query']!, _queryMeta),
      );
    } else if (isInserting) {
      context.missing(_queryMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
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
  SmartFolder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SmartFolder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      query: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}query'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SmartFoldersTable createAlias(String alias) {
    return $SmartFoldersTable(attachedDatabase, alias);
  }
}

class SmartFolder extends DataClass implements Insertable<SmartFolder> {
  final String id;
  final String name;
  final String query;

  /// Имя иконки Material Symbols.
  final String icon;

  /// Цвет из FolderPalette; без выбора — по месту в списке.
  final String? color;
  final int sortOrder;
  final DateTime createdAt;
  const SmartFolder({
    required this.id,
    required this.name,
    required this.query,
    required this.icon,
    this.color,
    required this.sortOrder,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['query'] = Variable<String>(query);
    map['icon'] = Variable<String>(icon);
    if (!nullToAbsent || color != null) {
      map['color'] = Variable<String>(color);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SmartFoldersCompanion toCompanion(bool nullToAbsent) {
    return SmartFoldersCompanion(
      id: Value(id),
      name: Value(name),
      query: Value(query),
      icon: Value(icon),
      color: color == null && nullToAbsent
          ? const Value.absent()
          : Value(color),
      sortOrder: Value(sortOrder),
      createdAt: Value(createdAt),
    );
  }

  factory SmartFolder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SmartFolder(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      query: serializer.fromJson<String>(json['query']),
      icon: serializer.fromJson<String>(json['icon']),
      color: serializer.fromJson<String?>(json['color']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'query': serializer.toJson<String>(query),
      'icon': serializer.toJson<String>(icon),
      'color': serializer.toJson<String?>(color),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SmartFolder copyWith({
    String? id,
    String? name,
    String? query,
    String? icon,
    Value<String?> color = const Value.absent(),
    int? sortOrder,
    DateTime? createdAt,
  }) => SmartFolder(
    id: id ?? this.id,
    name: name ?? this.name,
    query: query ?? this.query,
    icon: icon ?? this.icon,
    color: color.present ? color.value : this.color,
    sortOrder: sortOrder ?? this.sortOrder,
    createdAt: createdAt ?? this.createdAt,
  );
  SmartFolder copyWithCompanion(SmartFoldersCompanion data) {
    return SmartFolder(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      query: data.query.present ? data.query.value : this.query,
      icon: data.icon.present ? data.icon.value : this.icon,
      color: data.color.present ? data.color.value : this.color,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SmartFolder(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('query: $query, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, query, icon, color, sortOrder, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SmartFolder &&
          other.id == this.id &&
          other.name == this.name &&
          other.query == this.query &&
          other.icon == this.icon &&
          other.color == this.color &&
          other.sortOrder == this.sortOrder &&
          other.createdAt == this.createdAt);
}

class SmartFoldersCompanion extends UpdateCompanion<SmartFolder> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> query;
  final Value<String> icon;
  final Value<String?> color;
  final Value<int> sortOrder;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const SmartFoldersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.query = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SmartFoldersCompanion.insert({
    required String id,
    required String name,
    required String query,
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.sortOrder = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       query = Value(query),
       createdAt = Value(createdAt);
  static Insertable<SmartFolder> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? query,
    Expression<String>? icon,
    Expression<String>? color,
    Expression<int>? sortOrder,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (query != null) 'query': query,
      if (icon != null) 'icon': icon,
      if (color != null) 'color': color,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SmartFoldersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? query,
    Value<String>? icon,
    Value<String?>? color,
    Value<int>? sortOrder,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return SmartFoldersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      query: query ?? this.query,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      sortOrder: sortOrder ?? this.sortOrder,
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
    if (query.present) {
      map['query'] = Variable<String>(query.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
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
    return (StringBuffer('SmartFoldersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('query: $query, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RuleHitsTable extends RuleHits with TableInfo<$RuleHitsTable, RuleHit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RuleHitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ruleIdMeta = const VerificationMeta('ruleId');
  @override
  late final GeneratedColumn<String> ruleId = GeneratedColumn<String>(
    'rule_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [itemId, ruleId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rule_hits';
  @override
  VerificationContext validateIntegrity(
    Insertable<RuleHit> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('rule_id')) {
      context.handle(
        _ruleIdMeta,
        ruleId.isAcceptableOrUnknown(data['rule_id']!, _ruleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ruleIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemId, ruleId};
  @override
  RuleHit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RuleHit(
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      ruleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule_id'],
      )!,
    );
  }

  @override
  $RuleHitsTable createAlias(String alias) {
    return $RuleHitsTable(attachedDatabase, alias);
  }
}

class RuleHit extends DataClass implements Insertable<RuleHit> {
  final String itemId;
  final String ruleId;
  const RuleHit({required this.itemId, required this.ruleId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_id'] = Variable<String>(itemId);
    map['rule_id'] = Variable<String>(ruleId);
    return map;
  }

  RuleHitsCompanion toCompanion(bool nullToAbsent) {
    return RuleHitsCompanion(itemId: Value(itemId), ruleId: Value(ruleId));
  }

  factory RuleHit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RuleHit(
      itemId: serializer.fromJson<String>(json['itemId']),
      ruleId: serializer.fromJson<String>(json['ruleId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemId': serializer.toJson<String>(itemId),
      'ruleId': serializer.toJson<String>(ruleId),
    };
  }

  RuleHit copyWith({String? itemId, String? ruleId}) =>
      RuleHit(itemId: itemId ?? this.itemId, ruleId: ruleId ?? this.ruleId);
  RuleHit copyWithCompanion(RuleHitsCompanion data) {
    return RuleHit(
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      ruleId: data.ruleId.present ? data.ruleId.value : this.ruleId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RuleHit(')
          ..write('itemId: $itemId, ')
          ..write('ruleId: $ruleId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(itemId, ruleId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RuleHit &&
          other.itemId == this.itemId &&
          other.ruleId == this.ruleId);
}

class RuleHitsCompanion extends UpdateCompanion<RuleHit> {
  final Value<String> itemId;
  final Value<String> ruleId;
  final Value<int> rowid;
  const RuleHitsCompanion({
    this.itemId = const Value.absent(),
    this.ruleId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RuleHitsCompanion.insert({
    required String itemId,
    required String ruleId,
    this.rowid = const Value.absent(),
  }) : itemId = Value(itemId),
       ruleId = Value(ruleId);
  static Insertable<RuleHit> custom({
    Expression<String>? itemId,
    Expression<String>? ruleId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemId != null) 'item_id': itemId,
      if (ruleId != null) 'rule_id': ruleId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RuleHitsCompanion copyWith({
    Value<String>? itemId,
    Value<String>? ruleId,
    Value<int>? rowid,
  }) {
    return RuleHitsCompanion(
      itemId: itemId ?? this.itemId,
      ruleId: ruleId ?? this.ruleId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (ruleId.present) {
      map['rule_id'] = Variable<String>(ruleId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RuleHitsCompanion(')
          ..write('itemId: $itemId, ')
          ..write('ruleId: $ruleId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncEntriesTable extends SyncEntries
    with TableInfo<$SyncEntriesTable, SyncEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _fileMeta = const VerificationMeta('file');
  @override
  late final GeneratedColumn<String> file = GeneratedColumn<String>(
    'file',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revMeta = const VerificationMeta('rev');
  @override
  late final GeneratedColumn<int> rev = GeneratedColumn<int>(
    'rev',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hashMeta = const VerificationMeta('hash');
  @override
  late final GeneratedColumn<String> hash = GeneratedColumn<String>(
    'hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeMeta = const VerificationMeta('size');
  @override
  late final GeneratedColumn<int> size = GeneratedColumn<int>(
    'size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mtimeMeta = const VerificationMeta('mtime');
  @override
  late final GeneratedColumn<int> mtime = GeneratedColumn<int>(
    'mtime',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [file, path, rev, hash, size, mtime];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('file')) {
      context.handle(
        _fileMeta,
        file.isAcceptableOrUnknown(data['file']!, _fileMeta),
      );
    } else if (isInserting) {
      context.missing(_fileMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('rev')) {
      context.handle(
        _revMeta,
        rev.isAcceptableOrUnknown(data['rev']!, _revMeta),
      );
    } else if (isInserting) {
      context.missing(_revMeta);
    }
    if (data.containsKey('hash')) {
      context.handle(
        _hashMeta,
        hash.isAcceptableOrUnknown(data['hash']!, _hashMeta),
      );
    } else if (isInserting) {
      context.missing(_hashMeta);
    }
    if (data.containsKey('size')) {
      context.handle(
        _sizeMeta,
        size.isAcceptableOrUnknown(data['size']!, _sizeMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeMeta);
    }
    if (data.containsKey('mtime')) {
      context.handle(
        _mtimeMeta,
        mtime.isAcceptableOrUnknown(data['mtime']!, _mtimeMeta),
      );
    } else if (isInserting) {
      context.missing(_mtimeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {file};
  @override
  SyncEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncEntry(
      file: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      rev: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rev'],
      )!,
      hash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hash'],
      )!,
      size: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size'],
      )!,
      mtime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mtime'],
      )!,
    );
  }

  @override
  $SyncEntriesTable createAlias(String alias) {
    return $SyncEntriesTable(attachedDatabase, alias);
  }
}

class SyncEntry extends DataClass implements Insertable<SyncEntry> {
  /// Номер файла на сервере: от ключа хранилища и пути.
  final String file;
  final String path;
  final int rev;

  /// Отпечаток содержимого ревизии; пустой — на сервере удалён.
  final String hash;

  /// Размер и время файла на диске, когда он совпадал с ревизией; -1 — не совпадал.
  final int size;
  final int mtime;
  const SyncEntry({
    required this.file,
    required this.path,
    required this.rev,
    required this.hash,
    required this.size,
    required this.mtime,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['file'] = Variable<String>(file);
    map['path'] = Variable<String>(path);
    map['rev'] = Variable<int>(rev);
    map['hash'] = Variable<String>(hash);
    map['size'] = Variable<int>(size);
    map['mtime'] = Variable<int>(mtime);
    return map;
  }

  SyncEntriesCompanion toCompanion(bool nullToAbsent) {
    return SyncEntriesCompanion(
      file: Value(file),
      path: Value(path),
      rev: Value(rev),
      hash: Value(hash),
      size: Value(size),
      mtime: Value(mtime),
    );
  }

  factory SyncEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncEntry(
      file: serializer.fromJson<String>(json['file']),
      path: serializer.fromJson<String>(json['path']),
      rev: serializer.fromJson<int>(json['rev']),
      hash: serializer.fromJson<String>(json['hash']),
      size: serializer.fromJson<int>(json['size']),
      mtime: serializer.fromJson<int>(json['mtime']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'file': serializer.toJson<String>(file),
      'path': serializer.toJson<String>(path),
      'rev': serializer.toJson<int>(rev),
      'hash': serializer.toJson<String>(hash),
      'size': serializer.toJson<int>(size),
      'mtime': serializer.toJson<int>(mtime),
    };
  }

  SyncEntry copyWith({
    String? file,
    String? path,
    int? rev,
    String? hash,
    int? size,
    int? mtime,
  }) => SyncEntry(
    file: file ?? this.file,
    path: path ?? this.path,
    rev: rev ?? this.rev,
    hash: hash ?? this.hash,
    size: size ?? this.size,
    mtime: mtime ?? this.mtime,
  );
  SyncEntry copyWithCompanion(SyncEntriesCompanion data) {
    return SyncEntry(
      file: data.file.present ? data.file.value : this.file,
      path: data.path.present ? data.path.value : this.path,
      rev: data.rev.present ? data.rev.value : this.rev,
      hash: data.hash.present ? data.hash.value : this.hash,
      size: data.size.present ? data.size.value : this.size,
      mtime: data.mtime.present ? data.mtime.value : this.mtime,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncEntry(')
          ..write('file: $file, ')
          ..write('path: $path, ')
          ..write('rev: $rev, ')
          ..write('hash: $hash, ')
          ..write('size: $size, ')
          ..write('mtime: $mtime')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(file, path, rev, hash, size, mtime);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncEntry &&
          other.file == this.file &&
          other.path == this.path &&
          other.rev == this.rev &&
          other.hash == this.hash &&
          other.size == this.size &&
          other.mtime == this.mtime);
}

class SyncEntriesCompanion extends UpdateCompanion<SyncEntry> {
  final Value<String> file;
  final Value<String> path;
  final Value<int> rev;
  final Value<String> hash;
  final Value<int> size;
  final Value<int> mtime;
  final Value<int> rowid;
  const SyncEntriesCompanion({
    this.file = const Value.absent(),
    this.path = const Value.absent(),
    this.rev = const Value.absent(),
    this.hash = const Value.absent(),
    this.size = const Value.absent(),
    this.mtime = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncEntriesCompanion.insert({
    required String file,
    required String path,
    required int rev,
    required String hash,
    required int size,
    required int mtime,
    this.rowid = const Value.absent(),
  }) : file = Value(file),
       path = Value(path),
       rev = Value(rev),
       hash = Value(hash),
       size = Value(size),
       mtime = Value(mtime);
  static Insertable<SyncEntry> custom({
    Expression<String>? file,
    Expression<String>? path,
    Expression<int>? rev,
    Expression<String>? hash,
    Expression<int>? size,
    Expression<int>? mtime,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (file != null) 'file': file,
      if (path != null) 'path': path,
      if (rev != null) 'rev': rev,
      if (hash != null) 'hash': hash,
      if (size != null) 'size': size,
      if (mtime != null) 'mtime': mtime,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncEntriesCompanion copyWith({
    Value<String>? file,
    Value<String>? path,
    Value<int>? rev,
    Value<String>? hash,
    Value<int>? size,
    Value<int>? mtime,
    Value<int>? rowid,
  }) {
    return SyncEntriesCompanion(
      file: file ?? this.file,
      path: path ?? this.path,
      rev: rev ?? this.rev,
      hash: hash ?? this.hash,
      size: size ?? this.size,
      mtime: mtime ?? this.mtime,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (file.present) {
      map['file'] = Variable<String>(file.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (rev.present) {
      map['rev'] = Variable<int>(rev.value);
    }
    if (hash.present) {
      map['hash'] = Variable<String>(hash.value);
    }
    if (size.present) {
      map['size'] = Variable<int>(size.value);
    }
    if (mtime.present) {
      map['mtime'] = Variable<int>(mtime.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncEntriesCompanion(')
          ..write('file: $file, ')
          ..write('path: $path, ')
          ..write('rev: $rev, ')
          ..write('hash: $hash, ')
          ..write('size: $size, ')
          ..write('mtime: $mtime, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncShadowsTable extends SyncShadows
    with TableInfo<$SyncShadowsTable, SyncShadow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncShadowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _fileMeta = const VerificationMeta('file');
  @override
  late final GeneratedColumn<String> file = GeneratedColumn<String>(
    'file',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [file, body];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_shadows';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncShadow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('file')) {
      context.handle(
        _fileMeta,
        file.isAcceptableOrUnknown(data['file']!, _fileMeta),
      );
    } else if (isInserting) {
      context.missing(_fileMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {file};
  @override
  SyncShadow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncShadow(
      file: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
    );
  }

  @override
  $SyncShadowsTable createAlias(String alias) {
    return $SyncShadowsTable(attachedDatabase, alias);
  }
}

class SyncShadow extends DataClass implements Insertable<SyncShadow> {
  final String file;
  final String body;
  const SyncShadow({required this.file, required this.body});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['file'] = Variable<String>(file);
    map['body'] = Variable<String>(body);
    return map;
  }

  SyncShadowsCompanion toCompanion(bool nullToAbsent) {
    return SyncShadowsCompanion(file: Value(file), body: Value(body));
  }

  factory SyncShadow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncShadow(
      file: serializer.fromJson<String>(json['file']),
      body: serializer.fromJson<String>(json['body']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'file': serializer.toJson<String>(file),
      'body': serializer.toJson<String>(body),
    };
  }

  SyncShadow copyWith({String? file, String? body}) =>
      SyncShadow(file: file ?? this.file, body: body ?? this.body);
  SyncShadow copyWithCompanion(SyncShadowsCompanion data) {
    return SyncShadow(
      file: data.file.present ? data.file.value : this.file,
      body: data.body.present ? data.body.value : this.body,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncShadow(')
          ..write('file: $file, ')
          ..write('body: $body')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(file, body);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncShadow &&
          other.file == this.file &&
          other.body == this.body);
}

class SyncShadowsCompanion extends UpdateCompanion<SyncShadow> {
  final Value<String> file;
  final Value<String> body;
  final Value<int> rowid;
  const SyncShadowsCompanion({
    this.file = const Value.absent(),
    this.body = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncShadowsCompanion.insert({
    required String file,
    required String body,
    this.rowid = const Value.absent(),
  }) : file = Value(file),
       body = Value(body);
  static Insertable<SyncShadow> custom({
    Expression<String>? file,
    Expression<String>? body,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (file != null) 'file': file,
      if (body != null) 'body': body,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncShadowsCompanion copyWith({
    Value<String>? file,
    Value<String>? body,
    Value<int>? rowid,
  }) {
    return SyncShadowsCompanion(
      file: file ?? this.file,
      body: body ?? this.body,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (file.present) {
      map['file'] = Variable<String>(file.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncShadowsCompanion(')
          ..write('file: $file, ')
          ..write('body: $body, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ShareLinksTable extends ShareLinks
    with TableInfo<$ShareLinksTable, ShareLink> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ShareLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _shareIdMeta = const VerificationMeta(
    'shareId',
  );
  @override
  late final GeneratedColumn<String> shareId = GeneratedColumn<String>(
    'share_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shareKeyEncMeta = const VerificationMeta(
    'shareKeyEnc',
  );
  @override
  late final GeneratedColumn<Uint8List> shareKeyEnc =
      GeneratedColumn<Uint8List>(
        'share_key_enc',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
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
  List<GeneratedColumn> get $columns => [shareId, path, shareKeyEnc, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'share_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShareLink> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('share_id')) {
      context.handle(
        _shareIdMeta,
        shareId.isAcceptableOrUnknown(data['share_id']!, _shareIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shareIdMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('share_key_enc')) {
      context.handle(
        _shareKeyEncMeta,
        shareKeyEnc.isAcceptableOrUnknown(
          data['share_key_enc']!,
          _shareKeyEncMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_shareKeyEncMeta);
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
  Set<GeneratedColumn> get $primaryKey => {shareId};
  @override
  ShareLink map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShareLink(
      shareId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}share_id'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      shareKeyEnc: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}share_key_enc'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ShareLinksTable createAlias(String alias) {
    return $ShareLinksTable(attachedDatabase, alias);
  }
}

class ShareLink extends DataClass implements Insertable<ShareLink> {
  final String shareId;

  /// Путь заметки или папки в хранилище.
  final String path;

  /// Ключ ссылки (32 байта), зашифрованный ключом хранилища (VaultKey.sealChunk).
  final Uint8List shareKeyEnc;
  final DateTime createdAt;
  const ShareLink({
    required this.shareId,
    required this.path,
    required this.shareKeyEnc,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['share_id'] = Variable<String>(shareId);
    map['path'] = Variable<String>(path);
    map['share_key_enc'] = Variable<Uint8List>(shareKeyEnc);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ShareLinksCompanion toCompanion(bool nullToAbsent) {
    return ShareLinksCompanion(
      shareId: Value(shareId),
      path: Value(path),
      shareKeyEnc: Value(shareKeyEnc),
      createdAt: Value(createdAt),
    );
  }

  factory ShareLink.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShareLink(
      shareId: serializer.fromJson<String>(json['shareId']),
      path: serializer.fromJson<String>(json['path']),
      shareKeyEnc: serializer.fromJson<Uint8List>(json['shareKeyEnc']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'shareId': serializer.toJson<String>(shareId),
      'path': serializer.toJson<String>(path),
      'shareKeyEnc': serializer.toJson<Uint8List>(shareKeyEnc),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ShareLink copyWith({
    String? shareId,
    String? path,
    Uint8List? shareKeyEnc,
    DateTime? createdAt,
  }) => ShareLink(
    shareId: shareId ?? this.shareId,
    path: path ?? this.path,
    shareKeyEnc: shareKeyEnc ?? this.shareKeyEnc,
    createdAt: createdAt ?? this.createdAt,
  );
  ShareLink copyWithCompanion(ShareLinksCompanion data) {
    return ShareLink(
      shareId: data.shareId.present ? data.shareId.value : this.shareId,
      path: data.path.present ? data.path.value : this.path,
      shareKeyEnc: data.shareKeyEnc.present
          ? data.shareKeyEnc.value
          : this.shareKeyEnc,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShareLink(')
          ..write('shareId: $shareId, ')
          ..write('path: $path, ')
          ..write('shareKeyEnc: $shareKeyEnc, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    shareId,
    path,
    $driftBlobEquality.hash(shareKeyEnc),
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShareLink &&
          other.shareId == this.shareId &&
          other.path == this.path &&
          $driftBlobEquality.equals(other.shareKeyEnc, this.shareKeyEnc) &&
          other.createdAt == this.createdAt);
}

class ShareLinksCompanion extends UpdateCompanion<ShareLink> {
  final Value<String> shareId;
  final Value<String> path;
  final Value<Uint8List> shareKeyEnc;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ShareLinksCompanion({
    this.shareId = const Value.absent(),
    this.path = const Value.absent(),
    this.shareKeyEnc = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ShareLinksCompanion.insert({
    required String shareId,
    required String path,
    required Uint8List shareKeyEnc,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : shareId = Value(shareId),
       path = Value(path),
       shareKeyEnc = Value(shareKeyEnc),
       createdAt = Value(createdAt);
  static Insertable<ShareLink> custom({
    Expression<String>? shareId,
    Expression<String>? path,
    Expression<Uint8List>? shareKeyEnc,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (shareId != null) 'share_id': shareId,
      if (path != null) 'path': path,
      if (shareKeyEnc != null) 'share_key_enc': shareKeyEnc,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ShareLinksCompanion copyWith({
    Value<String>? shareId,
    Value<String>? path,
    Value<Uint8List>? shareKeyEnc,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ShareLinksCompanion(
      shareId: shareId ?? this.shareId,
      path: path ?? this.path,
      shareKeyEnc: shareKeyEnc ?? this.shareKeyEnc,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (shareId.present) {
      map['share_id'] = Variable<String>(shareId.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (shareKeyEnc.present) {
      map['share_key_enc'] = Variable<Uint8List>(shareKeyEnc.value);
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
    return (StringBuffer('ShareLinksCompanion(')
          ..write('shareId: $shareId, ')
          ..write('path: $path, ')
          ..write('shareKeyEnc: $shareKeyEnc, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ItemsTable items = $ItemsTable(this);
  late final $AttachmentsTable attachments = $AttachmentsTable(this);
  late final $FileJobsTable fileJobs = $FileJobsTable(this);
  late final $FactsTable facts = $FactsTable(this);
  late final $ExtractorRunsTable extractorRuns = $ExtractorRunsTable(this);
  late final $FoldersTable folders = $FoldersTable(this);
  late final $TagsTable tags = $TagsTable(this);
  late final $ItemTagsTable itemTags = $ItemTagsTable(this);
  late final $RulesTable rules = $RulesTable(this);
  late final $LinksTable links = $LinksTable(this);
  late final $AiJobsTable aiJobs = $AiJobsTable(this);
  late final $AiLogTable aiLog = $AiLogTable(this);
  late final $WordStatsTable wordStats = $WordStatsTable(this);
  late final $CorrectionsTable corrections = $CorrectionsTable(this);
  late final $CanvasPositionsTable canvasPositions = $CanvasPositionsTable(
    this,
  );
  late final $VaultQueueTable vaultQueue = $VaultQueueTable(this);
  late final $VaultFilesTable vaultFiles = $VaultFilesTable(this);
  late final $VaultFlagsTable vaultFlags = $VaultFlagsTable(this);
  late final $PlacesTable places = $PlacesTable(this);
  late final $HighlightsTable highlights = $HighlightsTable(this);
  late final $NoteVersionsTable noteVersions = $NoteVersionsTable(this);
  late final $SmartFoldersTable smartFolders = $SmartFoldersTable(this);
  late final $RuleHitsTable ruleHits = $RuleHitsTable(this);
  late final $SyncEntriesTable syncEntries = $SyncEntriesTable(this);
  late final $SyncShadowsTable syncShadows = $SyncShadowsTable(this);
  late final $ShareLinksTable shareLinks = $ShareLinksTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    items,
    attachments,
    fileJobs,
    facts,
    extractorRuns,
    folders,
    tags,
    itemTags,
    rules,
    links,
    aiJobs,
    aiLog,
    wordStats,
    corrections,
    canvasPositions,
    vaultQueue,
    vaultFiles,
    vaultFlags,
    places,
    highlights,
    noteVersions,
    smartFolders,
    ruleHits,
    syncEntries,
    syncShadows,
    shareLinks,
  ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$ItemsTableCreateCompanionBuilder = ItemsCompanion Function({
  required String id,
  required ItemKind kind,
  required String title,
  Value<String> body,
  Value<String?> url,
  Value<String?> folderId,
  Value<SortState> sortState,
  Value<SortedBy> sortedBy,
  Value<String?> aiDescription,
  Value<String?> transcript,
  Value<String?> coverPath,
  Value<String?> previewText,
  Value<String?> previewSite,
  Value<String?> previewAuthor,
  Value<int?> durationSeconds,
  Value<DateTime?> previewAt,
  Value<double?> latitude,
  Value<double?> longitude,
  Value<String?> placeName,
  Value<DateTime?> reminderAt,
  Value<PlaceReminderKind?> remindPlace,
  Value<double?> remindLatitude,
  Value<double?> remindLongitude,
  Value<String?> remindPlaceName,
  Value<String?> remindPlaceRef,
  Value<DateTime?> remindPlaceDay,
  Value<DateTime?> pinnedAt,
  Value<String?> document,
  Value<bool> titleAuto,
  Value<DateTime?> noticeAt,
  Value<DateTime?> openedAt,
  Value<DateTime?> goneAt,
  Value<bool> goneKept,
  Value<DateTime?> linkCheckedAt,
  Value<double?> readPosition,
  Value<String?> properties,
  Value<String> factsText,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$ItemsTableUpdateCompanionBuilder = ItemsCompanion Function({
  Value<String> id,
  Value<ItemKind> kind,
  Value<String> title,
  Value<String> body,
  Value<String?> url,
  Value<String?> folderId,
  Value<SortState> sortState,
  Value<SortedBy> sortedBy,
  Value<String?> aiDescription,
  Value<String?> transcript,
  Value<String?> coverPath,
  Value<String?> previewText,
  Value<String?> previewSite,
  Value<String?> previewAuthor,
  Value<int?> durationSeconds,
  Value<DateTime?> previewAt,
  Value<double?> latitude,
  Value<double?> longitude,
  Value<String?> placeName,
  Value<DateTime?> reminderAt,
  Value<PlaceReminderKind?> remindPlace,
  Value<double?> remindLatitude,
  Value<double?> remindLongitude,
  Value<String?> remindPlaceName,
  Value<String?> remindPlaceRef,
  Value<DateTime?> remindPlaceDay,
  Value<DateTime?> pinnedAt,
  Value<String?> document,
  Value<bool> titleAuto,
  Value<DateTime?> noticeAt,
  Value<DateTime?> openedAt,
  Value<DateTime?> goneAt,
  Value<bool> goneKept,
  Value<DateTime?> linkCheckedAt,
  Value<double?> readPosition,
  Value<String?> properties,
  Value<String> factsText,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

class $$ItemsTableFilterComposer extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<ItemKind, ItemKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folderId => $composableBuilder(
    column: $table.folderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SortState, SortState, String> get sortState =>
      $composableBuilder(
        column: $table.sortState,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<SortedBy, SortedBy, String> get sortedBy =>
      $composableBuilder(
        column: $table.sortedBy,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get aiDescription => $composableBuilder(
    column: $table.aiDescription,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverPath => $composableBuilder(
    column: $table.coverPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get previewText => $composableBuilder(
    column: $table.previewText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get previewSite => $composableBuilder(
    column: $table.previewSite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get previewAuthor => $composableBuilder(
    column: $table.previewAuthor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get previewAt => $composableBuilder(
    column: $table.previewAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get placeName => $composableBuilder(
    column: $table.placeName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get reminderAt => $composableBuilder(
    column: $table.reminderAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PlaceReminderKind?, PlaceReminderKind, String>
  get remindPlace => $composableBuilder(
    column: $table.remindPlace,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<double> get remindLatitude => $composableBuilder(
    column: $table.remindLatitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get remindLongitude => $composableBuilder(
    column: $table.remindLongitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remindPlaceName => $composableBuilder(
    column: $table.remindPlaceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remindPlaceRef => $composableBuilder(
    column: $table.remindPlaceRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get remindPlaceDay => $composableBuilder(
    column: $table.remindPlaceDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get pinnedAt => $composableBuilder(
    column: $table.pinnedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get document => $composableBuilder(
    column: $table.document,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get titleAuto => $composableBuilder(
    column: $table.titleAuto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get noticeAt => $composableBuilder(
    column: $table.noticeAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get goneAt => $composableBuilder(
    column: $table.goneAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get goneKept => $composableBuilder(
    column: $table.goneKept,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get linkCheckedAt => $composableBuilder(
    column: $table.linkCheckedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get readPosition => $composableBuilder(
    column: $table.readPosition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get properties => $composableBuilder(
    column: $table.properties,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get factsText => $composableBuilder(
    column: $table.factsText,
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

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folderId => $composableBuilder(
    column: $table.folderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sortState => $composableBuilder(
    column: $table.sortState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sortedBy => $composableBuilder(
    column: $table.sortedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiDescription => $composableBuilder(
    column: $table.aiDescription,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverPath => $composableBuilder(
    column: $table.coverPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get previewText => $composableBuilder(
    column: $table.previewText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get previewSite => $composableBuilder(
    column: $table.previewSite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get previewAuthor => $composableBuilder(
    column: $table.previewAuthor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get previewAt => $composableBuilder(
    column: $table.previewAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get placeName => $composableBuilder(
    column: $table.placeName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get reminderAt => $composableBuilder(
    column: $table.reminderAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remindPlace => $composableBuilder(
    column: $table.remindPlace,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get remindLatitude => $composableBuilder(
    column: $table.remindLatitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get remindLongitude => $composableBuilder(
    column: $table.remindLongitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remindPlaceName => $composableBuilder(
    column: $table.remindPlaceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remindPlaceRef => $composableBuilder(
    column: $table.remindPlaceRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get remindPlaceDay => $composableBuilder(
    column: $table.remindPlaceDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get pinnedAt => $composableBuilder(
    column: $table.pinnedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get document => $composableBuilder(
    column: $table.document,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get titleAuto => $composableBuilder(
    column: $table.titleAuto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get noticeAt => $composableBuilder(
    column: $table.noticeAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get goneAt => $composableBuilder(
    column: $table.goneAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get goneKept => $composableBuilder(
    column: $table.goneKept,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get linkCheckedAt => $composableBuilder(
    column: $table.linkCheckedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get readPosition => $composableBuilder(
    column: $table.readPosition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get properties => $composableBuilder(
    column: $table.properties,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get factsText => $composableBuilder(
    column: $table.factsText,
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

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ItemKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get folderId =>
      $composableBuilder(column: $table.folderId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SortState, String> get sortState =>
      $composableBuilder(column: $table.sortState, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SortedBy, String> get sortedBy =>
      $composableBuilder(column: $table.sortedBy, builder: (column) => column);

  GeneratedColumn<String> get aiDescription => $composableBuilder(
    column: $table.aiDescription,
    builder: (column) => column,
  );

  GeneratedColumn<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => column,
  );

  GeneratedColumn<String> get coverPath =>
      $composableBuilder(column: $table.coverPath, builder: (column) => column);

  GeneratedColumn<String> get previewText => $composableBuilder(
    column: $table.previewText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get previewSite => $composableBuilder(
    column: $table.previewSite,
    builder: (column) => column,
  );

  GeneratedColumn<String> get previewAuthor => $composableBuilder(
    column: $table.previewAuthor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get previewAt =>
      $composableBuilder(column: $table.previewAt, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<String> get placeName =>
      $composableBuilder(column: $table.placeName, builder: (column) => column);

  GeneratedColumn<DateTime> get reminderAt => $composableBuilder(
    column: $table.reminderAt,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<PlaceReminderKind?, String>
  get remindPlace => $composableBuilder(
    column: $table.remindPlace,
    builder: (column) => column,
  );

  GeneratedColumn<double> get remindLatitude => $composableBuilder(
    column: $table.remindLatitude,
    builder: (column) => column,
  );

  GeneratedColumn<double> get remindLongitude => $composableBuilder(
    column: $table.remindLongitude,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remindPlaceName => $composableBuilder(
    column: $table.remindPlaceName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remindPlaceRef => $composableBuilder(
    column: $table.remindPlaceRef,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get remindPlaceDay => $composableBuilder(
    column: $table.remindPlaceDay,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get pinnedAt =>
      $composableBuilder(column: $table.pinnedAt, builder: (column) => column);

  GeneratedColumn<String> get document =>
      $composableBuilder(column: $table.document, builder: (column) => column);

  GeneratedColumn<bool> get titleAuto =>
      $composableBuilder(column: $table.titleAuto, builder: (column) => column);

  GeneratedColumn<DateTime> get noticeAt =>
      $composableBuilder(column: $table.noticeAt, builder: (column) => column);

  GeneratedColumn<DateTime> get openedAt =>
      $composableBuilder(column: $table.openedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get goneAt =>
      $composableBuilder(column: $table.goneAt, builder: (column) => column);

  GeneratedColumn<bool> get goneKept =>
      $composableBuilder(column: $table.goneKept, builder: (column) => column);

  GeneratedColumn<DateTime> get linkCheckedAt => $composableBuilder(
    column: $table.linkCheckedAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get readPosition => $composableBuilder(
    column: $table.readPosition,
    builder: (column) => column,
  );

  GeneratedColumn<String> get properties => $composableBuilder(
    column: $table.properties,
    builder: (column) => column,
  );

  GeneratedColumn<String> get factsText =>
      $composableBuilder(column: $table.factsText, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$ItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItemsTable,
          Item,
          $$ItemsTableFilterComposer,
          $$ItemsTableOrderingComposer,
          $$ItemsTableAnnotationComposer,
          $$ItemsTableCreateCompanionBuilder,
          $$ItemsTableUpdateCompanionBuilder,
          (Item, BaseReferences<_$AppDatabase, $ItemsTable, Item>),
          Item,
          PrefetchHooks Function()
        > {
  $$ItemsTableTableManager(_$AppDatabase db, $ItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<ItemKind> kind = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<String?> url = const Value.absent(),
                Value<String?> folderId = const Value.absent(),
                Value<SortState> sortState = const Value.absent(),
                Value<SortedBy> sortedBy = const Value.absent(),
                Value<String?> aiDescription = const Value.absent(),
                Value<String?> transcript = const Value.absent(),
                Value<String?> coverPath = const Value.absent(),
                Value<String?> previewText = const Value.absent(),
                Value<String?> previewSite = const Value.absent(),
                Value<String?> previewAuthor = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<DateTime?> previewAt = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<String?> placeName = const Value.absent(),
                Value<DateTime?> reminderAt = const Value.absent(),
                Value<PlaceReminderKind?> remindPlace = const Value.absent(),
                Value<double?> remindLatitude = const Value.absent(),
                Value<double?> remindLongitude = const Value.absent(),
                Value<String?> remindPlaceName = const Value.absent(),
                Value<String?> remindPlaceRef = const Value.absent(),
                Value<DateTime?> remindPlaceDay = const Value.absent(),
                Value<DateTime?> pinnedAt = const Value.absent(),
                Value<String?> document = const Value.absent(),
                Value<bool> titleAuto = const Value.absent(),
                Value<DateTime?> noticeAt = const Value.absent(),
                Value<DateTime?> openedAt = const Value.absent(),
                Value<DateTime?> goneAt = const Value.absent(),
                Value<bool> goneKept = const Value.absent(),
                Value<DateTime?> linkCheckedAt = const Value.absent(),
                Value<double?> readPosition = const Value.absent(),
                Value<String?> properties = const Value.absent(),
                Value<String> factsText = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemsCompanion(
                id: id,
                kind: kind,
                title: title,
                body: body,
                url: url,
                folderId: folderId,
                sortState: sortState,
                sortedBy: sortedBy,
                aiDescription: aiDescription,
                transcript: transcript,
                coverPath: coverPath,
                previewText: previewText,
                previewSite: previewSite,
                previewAuthor: previewAuthor,
                durationSeconds: durationSeconds,
                previewAt: previewAt,
                latitude: latitude,
                longitude: longitude,
                placeName: placeName,
                reminderAt: reminderAt,
                remindPlace: remindPlace,
                remindLatitude: remindLatitude,
                remindLongitude: remindLongitude,
                remindPlaceName: remindPlaceName,
                remindPlaceRef: remindPlaceRef,
                remindPlaceDay: remindPlaceDay,
                pinnedAt: pinnedAt,
                document: document,
                titleAuto: titleAuto,
                noticeAt: noticeAt,
                openedAt: openedAt,
                goneAt: goneAt,
                goneKept: goneKept,
                linkCheckedAt: linkCheckedAt,
                readPosition: readPosition,
                properties: properties,
                factsText: factsText,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required ItemKind kind,
                required String title,
                Value<String> body = const Value.absent(),
                Value<String?> url = const Value.absent(),
                Value<String?> folderId = const Value.absent(),
                Value<SortState> sortState = const Value.absent(),
                Value<SortedBy> sortedBy = const Value.absent(),
                Value<String?> aiDescription = const Value.absent(),
                Value<String?> transcript = const Value.absent(),
                Value<String?> coverPath = const Value.absent(),
                Value<String?> previewText = const Value.absent(),
                Value<String?> previewSite = const Value.absent(),
                Value<String?> previewAuthor = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<DateTime?> previewAt = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<String?> placeName = const Value.absent(),
                Value<DateTime?> reminderAt = const Value.absent(),
                Value<PlaceReminderKind?> remindPlace = const Value.absent(),
                Value<double?> remindLatitude = const Value.absent(),
                Value<double?> remindLongitude = const Value.absent(),
                Value<String?> remindPlaceName = const Value.absent(),
                Value<String?> remindPlaceRef = const Value.absent(),
                Value<DateTime?> remindPlaceDay = const Value.absent(),
                Value<DateTime?> pinnedAt = const Value.absent(),
                Value<String?> document = const Value.absent(),
                Value<bool> titleAuto = const Value.absent(),
                Value<DateTime?> noticeAt = const Value.absent(),
                Value<DateTime?> openedAt = const Value.absent(),
                Value<DateTime?> goneAt = const Value.absent(),
                Value<bool> goneKept = const Value.absent(),
                Value<DateTime?> linkCheckedAt = const Value.absent(),
                Value<double?> readPosition = const Value.absent(),
                Value<String?> properties = const Value.absent(),
                Value<String> factsText = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemsCompanion.insert(
                id: id,
                kind: kind,
                title: title,
                body: body,
                url: url,
                folderId: folderId,
                sortState: sortState,
                sortedBy: sortedBy,
                aiDescription: aiDescription,
                transcript: transcript,
                coverPath: coverPath,
                previewText: previewText,
                previewSite: previewSite,
                previewAuthor: previewAuthor,
                durationSeconds: durationSeconds,
                previewAt: previewAt,
                latitude: latitude,
                longitude: longitude,
                placeName: placeName,
                reminderAt: reminderAt,
                remindPlace: remindPlace,
                remindLatitude: remindLatitude,
                remindLongitude: remindLongitude,
                remindPlaceName: remindPlaceName,
                remindPlaceRef: remindPlaceRef,
                remindPlaceDay: remindPlaceDay,
                pinnedAt: pinnedAt,
                document: document,
                titleAuto: titleAuto,
                noticeAt: noticeAt,
                openedAt: openedAt,
                goneAt: goneAt,
                goneKept: goneKept,
                linkCheckedAt: linkCheckedAt,
                readPosition: readPosition,
                properties: properties,
                factsText: factsText,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ItemsTable, Item>(table),
                  BaseReferences<_$AppDatabase, $ItemsTable, Item>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItemsTable,
      Item,
      $$ItemsTableFilterComposer,
      $$ItemsTableOrderingComposer,
      $$ItemsTableAnnotationComposer,
      $$ItemsTableCreateCompanionBuilder,
      $$ItemsTableUpdateCompanionBuilder,
      (Item, BaseReferences<_$AppDatabase, $ItemsTable, Item>),
      Item,
      PrefetchHooks Function()
    >;
typedef $$AttachmentsTableCreateCompanionBuilder =
    AttachmentsCompanion Function({
      required String id,
      required String itemId,
      required String path,
      required String mime,
      required int size,
      Value<int?> width,
      Value<int?> height,
      Value<String?> thumbPath,
      Value<int> position,
      Value<int> rowid,
    });
typedef $$AttachmentsTableUpdateCompanionBuilder =
    AttachmentsCompanion Function({
      Value<String> id,
      Value<String> itemId,
      Value<String> path,
      Value<String> mime,
      Value<int> size,
      Value<int?> width,
      Value<int?> height,
      Value<String?> thumbPath,
      Value<int> position,
      Value<int> rowid,
    });

class $$AttachmentsTableFilterComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableFilterComposer({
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

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mime => $composableBuilder(
    column: $table.mime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbPath => $composableBuilder(
    column: $table.thumbPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AttachmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableOrderingComposer({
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

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mime => $composableBuilder(
    column: $table.mime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbPath => $composableBuilder(
    column: $table.thumbPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AttachmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<String> get mime =>
      $composableBuilder(column: $table.mime, builder: (column) => column);

  GeneratedColumn<int> get size =>
      $composableBuilder(column: $table.size, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<String> get thumbPath =>
      $composableBuilder(column: $table.thumbPath, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$AttachmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttachmentsTable,
          Attachment,
          $$AttachmentsTableFilterComposer,
          $$AttachmentsTableOrderingComposer,
          $$AttachmentsTableAnnotationComposer,
          $$AttachmentsTableCreateCompanionBuilder,
          $$AttachmentsTableUpdateCompanionBuilder,
          (
            Attachment,
            BaseReferences<_$AppDatabase, $AttachmentsTable, Attachment>,
          ),
          Attachment,
          PrefetchHooks Function()
        > {
  $$AttachmentsTableTableManager(_$AppDatabase db, $AttachmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttachmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttachmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttachmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<String> mime = const Value.absent(),
                Value<int> size = const Value.absent(),
                Value<int?> width = const Value.absent(),
                Value<int?> height = const Value.absent(),
                Value<String?> thumbPath = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttachmentsCompanion(
                id: id,
                itemId: itemId,
                path: path,
                mime: mime,
                size: size,
                width: width,
                height: height,
                thumbPath: thumbPath,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String itemId,
                required String path,
                required String mime,
                required int size,
                Value<int?> width = const Value.absent(),
                Value<int?> height = const Value.absent(),
                Value<String?> thumbPath = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttachmentsCompanion.insert(
                id: id,
                itemId: itemId,
                path: path,
                mime: mime,
                size: size,
                width: width,
                height: height,
                thumbPath: thumbPath,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AttachmentsTable, Attachment>(table),
                  BaseReferences<_$AppDatabase, $AttachmentsTable, Attachment>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AttachmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttachmentsTable,
      Attachment,
      $$AttachmentsTableFilterComposer,
      $$AttachmentsTableOrderingComposer,
      $$AttachmentsTableAnnotationComposer,
      $$AttachmentsTableCreateCompanionBuilder,
      $$AttachmentsTableUpdateCompanionBuilder,
      (
        Attachment,
        BaseReferences<_$AppDatabase, $AttachmentsTable, Attachment>,
      ),
      Attachment,
      PrefetchHooks Function()
    >;
typedef $$FileJobsTableCreateCompanionBuilder = FileJobsCompanion Function({
  required String id,
  required String itemId,
  required int position,
  required String source,
  required String target,
  required String mime,
  required int size,
  Value<int> attempts,
  Value<String?> claimedBy,
  Value<int?> claimedUntil,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$FileJobsTableUpdateCompanionBuilder = FileJobsCompanion Function({
  Value<String> id,
  Value<String> itemId,
  Value<int> position,
  Value<String> source,
  Value<String> target,
  Value<String> mime,
  Value<int> size,
  Value<int> attempts,
  Value<String?> claimedBy,
  Value<int?> claimedUntil,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$FileJobsTableFilterComposer
    extends Composer<_$AppDatabase, $FileJobsTable> {
  $$FileJobsTableFilterComposer({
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

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mime => $composableBuilder(
    column: $table.mime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get claimedBy => $composableBuilder(
    column: $table.claimedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get claimedUntil => $composableBuilder(
    column: $table.claimedUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FileJobsTableOrderingComposer
    extends Composer<_$AppDatabase, $FileJobsTable> {
  $$FileJobsTableOrderingComposer({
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

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mime => $composableBuilder(
    column: $table.mime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get claimedBy => $composableBuilder(
    column: $table.claimedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get claimedUntil => $composableBuilder(
    column: $table.claimedUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FileJobsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FileJobsTable> {
  $$FileJobsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<String> get mime =>
      $composableBuilder(column: $table.mime, builder: (column) => column);

  GeneratedColumn<int> get size =>
      $composableBuilder(column: $table.size, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get claimedBy =>
      $composableBuilder(column: $table.claimedBy, builder: (column) => column);

  GeneratedColumn<int> get claimedUntil => $composableBuilder(
    column: $table.claimedUntil,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$FileJobsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FileJobsTable,
          FileJob,
          $$FileJobsTableFilterComposer,
          $$FileJobsTableOrderingComposer,
          $$FileJobsTableAnnotationComposer,
          $$FileJobsTableCreateCompanionBuilder,
          $$FileJobsTableUpdateCompanionBuilder,
          (FileJob, BaseReferences<_$AppDatabase, $FileJobsTable, FileJob>),
          FileJob,
          PrefetchHooks Function()
        > {
  $$FileJobsTableTableManager(_$AppDatabase db, $FileJobsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FileJobsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FileJobsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FileJobsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> target = const Value.absent(),
                Value<String> mime = const Value.absent(),
                Value<int> size = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> claimedBy = const Value.absent(),
                Value<int?> claimedUntil = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FileJobsCompanion(
                id: id,
                itemId: itemId,
                position: position,
                source: source,
                target: target,
                mime: mime,
                size: size,
                attempts: attempts,
                claimedBy: claimedBy,
                claimedUntil: claimedUntil,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String itemId,
                required int position,
                required String source,
                required String target,
                required String mime,
                required int size,
                Value<int> attempts = const Value.absent(),
                Value<String?> claimedBy = const Value.absent(),
                Value<int?> claimedUntil = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => FileJobsCompanion.insert(
                id: id,
                itemId: itemId,
                position: position,
                source: source,
                target: target,
                mime: mime,
                size: size,
                attempts: attempts,
                claimedBy: claimedBy,
                claimedUntil: claimedUntil,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FileJobsTable, FileJob>(table),
                  BaseReferences<_$AppDatabase, $FileJobsTable, FileJob>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FileJobsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FileJobsTable,
      FileJob,
      $$FileJobsTableFilterComposer,
      $$FileJobsTableOrderingComposer,
      $$FileJobsTableAnnotationComposer,
      $$FileJobsTableCreateCompanionBuilder,
      $$FileJobsTableUpdateCompanionBuilder,
      (FileJob, BaseReferences<_$AppDatabase, $FileJobsTable, FileJob>),
      FileJob,
      PrefetchHooks Function()
    >;
typedef $$FactsTableCreateCompanionBuilder = FactsCompanion Function({
  required String id,
  required String itemId,
  required String extractor,
  required FactKind kind,
  Value<String?> detail,
  required String value,
  Value<double?> number,
  Value<DateTime?> at,
  Value<int> position,
  Value<int> rowid,
});
typedef $$FactsTableUpdateCompanionBuilder = FactsCompanion Function({
  Value<String> id,
  Value<String> itemId,
  Value<String> extractor,
  Value<FactKind> kind,
  Value<String?> detail,
  Value<String> value,
  Value<double?> number,
  Value<DateTime?> at,
  Value<int> position,
  Value<int> rowid,
});

class $$FactsTableFilterComposer extends Composer<_$AppDatabase, $FactsTable> {
  $$FactsTableFilterComposer({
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

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extractor => $composableBuilder(
    column: $table.extractor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<FactKind, FactKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FactsTableOrderingComposer
    extends Composer<_$AppDatabase, $FactsTable> {
  $$FactsTableOrderingComposer({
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

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extractor => $composableBuilder(
    column: $table.extractor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detail => $composableBuilder(
    column: $table.detail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FactsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FactsTable> {
  $$FactsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get extractor =>
      $composableBuilder(column: $table.extractor, builder: (column) => column);

  GeneratedColumnWithTypeConverter<FactKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get detail =>
      $composableBuilder(column: $table.detail, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<double> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$FactsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FactsTable,
          Fact,
          $$FactsTableFilterComposer,
          $$FactsTableOrderingComposer,
          $$FactsTableAnnotationComposer,
          $$FactsTableCreateCompanionBuilder,
          $$FactsTableUpdateCompanionBuilder,
          (Fact, BaseReferences<_$AppDatabase, $FactsTable, Fact>),
          Fact,
          PrefetchHooks Function()
        > {
  $$FactsTableTableManager(_$AppDatabase db, $FactsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FactsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FactsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FactsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<String> extractor = const Value.absent(),
                Value<FactKind> kind = const Value.absent(),
                Value<String?> detail = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<double?> number = const Value.absent(),
                Value<DateTime?> at = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FactsCompanion(
                id: id,
                itemId: itemId,
                extractor: extractor,
                kind: kind,
                detail: detail,
                value: value,
                number: number,
                at: at,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String itemId,
                required String extractor,
                required FactKind kind,
                Value<String?> detail = const Value.absent(),
                required String value,
                Value<double?> number = const Value.absent(),
                Value<DateTime?> at = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FactsCompanion.insert(
                id: id,
                itemId: itemId,
                extractor: extractor,
                kind: kind,
                detail: detail,
                value: value,
                number: number,
                at: at,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FactsTable, Fact>(table),
                  BaseReferences<_$AppDatabase, $FactsTable, Fact>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FactsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FactsTable,
      Fact,
      $$FactsTableFilterComposer,
      $$FactsTableOrderingComposer,
      $$FactsTableAnnotationComposer,
      $$FactsTableCreateCompanionBuilder,
      $$FactsTableUpdateCompanionBuilder,
      (Fact, BaseReferences<_$AppDatabase, $FactsTable, Fact>),
      Fact,
      PrefetchHooks Function()
    >;
typedef $$ExtractorRunsTableCreateCompanionBuilder =
    ExtractorRunsCompanion Function({
      required String itemId,
      required String extractor,
      required int version,
      Value<String?> itemStamp,
      Value<int> attempts,
      Value<int?> nextTry,
      Value<String?> error,
      Value<int> rowid,
    });
typedef $$ExtractorRunsTableUpdateCompanionBuilder =
    ExtractorRunsCompanion Function({
      Value<String> itemId,
      Value<String> extractor,
      Value<int> version,
      Value<String?> itemStamp,
      Value<int> attempts,
      Value<int?> nextTry,
      Value<String?> error,
      Value<int> rowid,
    });

class $$ExtractorRunsTableFilterComposer
    extends Composer<_$AppDatabase, $ExtractorRunsTable> {
  $$ExtractorRunsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extractor => $composableBuilder(
    column: $table.extractor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemStamp => $composableBuilder(
    column: $table.itemStamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nextTry => $composableBuilder(
    column: $table.nextTry,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExtractorRunsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExtractorRunsTable> {
  $$ExtractorRunsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extractor => $composableBuilder(
    column: $table.extractor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemStamp => $composableBuilder(
    column: $table.itemStamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nextTry => $composableBuilder(
    column: $table.nextTry,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExtractorRunsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExtractorRunsTable> {
  $$ExtractorRunsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get extractor =>
      $composableBuilder(column: $table.extractor, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get itemStamp =>
      $composableBuilder(column: $table.itemStamp, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<int> get nextTry =>
      $composableBuilder(column: $table.nextTry, builder: (column) => column);

  GeneratedColumn<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => column);
}

class $$ExtractorRunsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExtractorRunsTable,
          ExtractorRun,
          $$ExtractorRunsTableFilterComposer,
          $$ExtractorRunsTableOrderingComposer,
          $$ExtractorRunsTableAnnotationComposer,
          $$ExtractorRunsTableCreateCompanionBuilder,
          $$ExtractorRunsTableUpdateCompanionBuilder,
          (
            ExtractorRun,
            BaseReferences<_$AppDatabase, $ExtractorRunsTable, ExtractorRun>,
          ),
          ExtractorRun,
          PrefetchHooks Function()
        > {
  $$ExtractorRunsTableTableManager(_$AppDatabase db, $ExtractorRunsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExtractorRunsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExtractorRunsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExtractorRunsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> itemId = const Value.absent(),
                Value<String> extractor = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<String?> itemStamp = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<int?> nextTry = const Value.absent(),
                Value<String?> error = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExtractorRunsCompanion(
                itemId: itemId,
                extractor: extractor,
                version: version,
                itemStamp: itemStamp,
                attempts: attempts,
                nextTry: nextTry,
                error: error,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String itemId,
                required String extractor,
                required int version,
                Value<String?> itemStamp = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<int?> nextTry = const Value.absent(),
                Value<String?> error = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExtractorRunsCompanion.insert(
                itemId: itemId,
                extractor: extractor,
                version: version,
                itemStamp: itemStamp,
                attempts: attempts,
                nextTry: nextTry,
                error: error,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExtractorRunsTable, ExtractorRun>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ExtractorRunsTable,
                    ExtractorRun
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExtractorRunsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExtractorRunsTable,
      ExtractorRun,
      $$ExtractorRunsTableFilterComposer,
      $$ExtractorRunsTableOrderingComposer,
      $$ExtractorRunsTableAnnotationComposer,
      $$ExtractorRunsTableCreateCompanionBuilder,
      $$ExtractorRunsTableUpdateCompanionBuilder,
      (
        ExtractorRun,
        BaseReferences<_$AppDatabase, $ExtractorRunsTable, ExtractorRun>,
      ),
      ExtractorRun,
      PrefetchHooks Function()
    >;
typedef $$FoldersTableCreateCompanionBuilder = FoldersCompanion Function({
  required String id,
  required String name,
  required String icon,
  required String shape,
  Value<String?> color,
  Value<String?> parentId,
  Value<int> sortOrder,
  Value<bool> createdByAi,
  Value<FolderView> view,
  Value<DateTime?> deletedAt,
  Value<bool> hidden,
  Value<int> rowid,
});
typedef $$FoldersTableUpdateCompanionBuilder = FoldersCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> icon,
  Value<String> shape,
  Value<String?> color,
  Value<String?> parentId,
  Value<int> sortOrder,
  Value<bool> createdByAi,
  Value<FolderView> view,
  Value<DateTime?> deletedAt,
  Value<bool> hidden,
  Value<int> rowid,
});

class $$FoldersTableFilterComposer
    extends Composer<_$AppDatabase, $FoldersTable> {
  $$FoldersTableFilterComposer({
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

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shape => $composableBuilder(
    column: $table.shape,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get createdByAi => $composableBuilder(
    column: $table.createdByAi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<FolderView, FolderView, String> get view =>
      $composableBuilder(
        column: $table.view,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FoldersTableOrderingComposer
    extends Composer<_$AppDatabase, $FoldersTable> {
  $$FoldersTableOrderingComposer({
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

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shape => $composableBuilder(
    column: $table.shape,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentId => $composableBuilder(
    column: $table.parentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get createdByAi => $composableBuilder(
    column: $table.createdByAi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get view => $composableBuilder(
    column: $table.view,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FoldersTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoldersTable> {
  $$FoldersTableAnnotationComposer({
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

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get shape =>
      $composableBuilder(column: $table.shape, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get parentId =>
      $composableBuilder(column: $table.parentId, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get createdByAi => $composableBuilder(
    column: $table.createdByAi,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<FolderView, String> get view =>
      $composableBuilder(column: $table.view, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<bool> get hidden =>
      $composableBuilder(column: $table.hidden, builder: (column) => column);
}

class $$FoldersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FoldersTable,
          Folder,
          $$FoldersTableFilterComposer,
          $$FoldersTableOrderingComposer,
          $$FoldersTableAnnotationComposer,
          $$FoldersTableCreateCompanionBuilder,
          $$FoldersTableUpdateCompanionBuilder,
          (Folder, BaseReferences<_$AppDatabase, $FoldersTable, Folder>),
          Folder,
          PrefetchHooks Function()
        > {
  $$FoldersTableTableManager(_$AppDatabase db, $FoldersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoldersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoldersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoldersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<String> shape = const Value.absent(),
                Value<String?> color = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> createdByAi = const Value.absent(),
                Value<FolderView> view = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<bool> hidden = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoldersCompanion(
                id: id,
                name: name,
                icon: icon,
                shape: shape,
                color: color,
                parentId: parentId,
                sortOrder: sortOrder,
                createdByAi: createdByAi,
                view: view,
                deletedAt: deletedAt,
                hidden: hidden,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String icon,
                required String shape,
                Value<String?> color = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> createdByAi = const Value.absent(),
                Value<FolderView> view = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<bool> hidden = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoldersCompanion.insert(
                id: id,
                name: name,
                icon: icon,
                shape: shape,
                color: color,
                parentId: parentId,
                sortOrder: sortOrder,
                createdByAi: createdByAi,
                view: view,
                deletedAt: deletedAt,
                hidden: hidden,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FoldersTable, Folder>(table),
                  BaseReferences<_$AppDatabase, $FoldersTable, Folder>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FoldersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FoldersTable,
      Folder,
      $$FoldersTableFilterComposer,
      $$FoldersTableOrderingComposer,
      $$FoldersTableAnnotationComposer,
      $$FoldersTableCreateCompanionBuilder,
      $$FoldersTableUpdateCompanionBuilder,
      (Folder, BaseReferences<_$AppDatabase, $FoldersTable, Folder>),
      Folder,
      PrefetchHooks Function()
    >;
typedef $$TagsTableCreateCompanionBuilder = TagsCompanion Function({
  required String id,
  required String name,
  Value<TagIconKind> iconKind,
  Value<String> iconValue,
  Value<bool> pinned,
  Value<int> pinOrder,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$TagsTableUpdateCompanionBuilder = TagsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<TagIconKind> iconKind,
  Value<String> iconValue,
  Value<bool> pinned,
  Value<int> pinOrder,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$TagsTableFilterComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<TagIconKind, TagIconKind, String>
  get iconKind => $composableBuilder(
    column: $table.iconKind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get iconValue => $composableBuilder(
    column: $table.iconValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pinned => $composableBuilder(
    column: $table.pinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pinOrder => $composableBuilder(
    column: $table.pinOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TagsTableOrderingComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableOrderingComposer({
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

  ColumnOrderings<String> get iconKind => $composableBuilder(
    column: $table.iconKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconValue => $composableBuilder(
    column: $table.iconValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pinned => $composableBuilder(
    column: $table.pinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pinOrder => $composableBuilder(
    column: $table.pinOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableAnnotationComposer({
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

  GeneratedColumnWithTypeConverter<TagIconKind, String> get iconKind =>
      $composableBuilder(column: $table.iconKind, builder: (column) => column);

  GeneratedColumn<String> get iconValue =>
      $composableBuilder(column: $table.iconValue, builder: (column) => column);

  GeneratedColumn<bool> get pinned =>
      $composableBuilder(column: $table.pinned, builder: (column) => column);

  GeneratedColumn<int> get pinOrder =>
      $composableBuilder(column: $table.pinOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$TagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TagsTable,
          Tag,
          $$TagsTableFilterComposer,
          $$TagsTableOrderingComposer,
          $$TagsTableAnnotationComposer,
          $$TagsTableCreateCompanionBuilder,
          $$TagsTableUpdateCompanionBuilder,
          (Tag, BaseReferences<_$AppDatabase, $TagsTable, Tag>),
          Tag,
          PrefetchHooks Function()
        > {
  $$TagsTableTableManager(_$AppDatabase db, $TagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<TagIconKind> iconKind = const Value.absent(),
                Value<String> iconValue = const Value.absent(),
                Value<bool> pinned = const Value.absent(),
                Value<int> pinOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TagsCompanion(
                id: id,
                name: name,
                iconKind: iconKind,
                iconValue: iconValue,
                pinned: pinned,
                pinOrder: pinOrder,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<TagIconKind> iconKind = const Value.absent(),
                Value<String> iconValue = const Value.absent(),
                Value<bool> pinned = const Value.absent(),
                Value<int> pinOrder = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => TagsCompanion.insert(
                id: id,
                name: name,
                iconKind: iconKind,
                iconValue: iconValue,
                pinned: pinned,
                pinOrder: pinOrder,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TagsTable, Tag>(table),
                  BaseReferences<_$AppDatabase, $TagsTable, Tag>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TagsTable,
      Tag,
      $$TagsTableFilterComposer,
      $$TagsTableOrderingComposer,
      $$TagsTableAnnotationComposer,
      $$TagsTableCreateCompanionBuilder,
      $$TagsTableUpdateCompanionBuilder,
      (Tag, BaseReferences<_$AppDatabase, $TagsTable, Tag>),
      Tag,
      PrefetchHooks Function()
    >;
typedef $$ItemTagsTableCreateCompanionBuilder = ItemTagsCompanion Function({
  required String itemId,
  required String tagId,
  required TagSource source,
  Value<int> rowid,
});
typedef $$ItemTagsTableUpdateCompanionBuilder = ItemTagsCompanion Function({
  Value<String> itemId,
  Value<String> tagId,
  Value<TagSource> source,
  Value<int> rowid,
});

class $$ItemTagsTableFilterComposer
    extends Composer<_$AppDatabase, $ItemTagsTable> {
  $$ItemTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tagId => $composableBuilder(
    column: $table.tagId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TagSource, TagSource, String> get source =>
      $composableBuilder(
        column: $table.source,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$ItemTagsTableOrderingComposer
    extends Composer<_$AppDatabase, $ItemTagsTable> {
  $$ItemTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tagId => $composableBuilder(
    column: $table.tagId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ItemTagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItemTagsTable> {
  $$ItemTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get tagId =>
      $composableBuilder(column: $table.tagId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TagSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);
}

class $$ItemTagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItemTagsTable,
          ItemTag,
          $$ItemTagsTableFilterComposer,
          $$ItemTagsTableOrderingComposer,
          $$ItemTagsTableAnnotationComposer,
          $$ItemTagsTableCreateCompanionBuilder,
          $$ItemTagsTableUpdateCompanionBuilder,
          (ItemTag, BaseReferences<_$AppDatabase, $ItemTagsTable, ItemTag>),
          ItemTag,
          PrefetchHooks Function()
        > {
  $$ItemTagsTableTableManager(_$AppDatabase db, $ItemTagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> itemId = const Value.absent(),
                Value<String> tagId = const Value.absent(),
                Value<TagSource> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemTagsCompanion(
                itemId: itemId,
                tagId: tagId,
                source: source,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String itemId,
                required String tagId,
                required TagSource source,
                Value<int> rowid = const Value.absent(),
              }) => ItemTagsCompanion.insert(
                itemId: itemId,
                tagId: tagId,
                source: source,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ItemTagsTable, ItemTag>(table),
                  BaseReferences<_$AppDatabase, $ItemTagsTable, ItemTag>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ItemTagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItemTagsTable,
      ItemTag,
      $$ItemTagsTableFilterComposer,
      $$ItemTagsTableOrderingComposer,
      $$ItemTagsTableAnnotationComposer,
      $$ItemTagsTableCreateCompanionBuilder,
      $$ItemTagsTableUpdateCompanionBuilder,
      (ItemTag, BaseReferences<_$AppDatabase, $ItemTagsTable, ItemTag>),
      ItemTag,
      PrefetchHooks Function()
    >;
typedef $$RulesTableCreateCompanionBuilder = RulesCompanion Function({
  required String id,
  required RuleConditionKind conditionKind,
  required String conditionValue,
  required RuleActionKind actionKind,
  required String actionValue,
  Value<bool> enabled,
  Value<int> sortOrder,
  Value<int> rowid,
});
typedef $$RulesTableUpdateCompanionBuilder = RulesCompanion Function({
  Value<String> id,
  Value<RuleConditionKind> conditionKind,
  Value<String> conditionValue,
  Value<RuleActionKind> actionKind,
  Value<String> actionValue,
  Value<bool> enabled,
  Value<int> sortOrder,
  Value<int> rowid,
});

class $$RulesTableFilterComposer extends Composer<_$AppDatabase, $RulesTable> {
  $$RulesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<RuleConditionKind, RuleConditionKind, String>
  get conditionKind => $composableBuilder(
    column: $table.conditionKind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get conditionValue => $composableBuilder(
    column: $table.conditionValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RuleActionKind, RuleActionKind, String>
  get actionKind => $composableBuilder(
    column: $table.actionKind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get actionValue => $composableBuilder(
    column: $table.actionValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RulesTableOrderingComposer
    extends Composer<_$AppDatabase, $RulesTable> {
  $$RulesTableOrderingComposer({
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

  ColumnOrderings<String> get conditionKind => $composableBuilder(
    column: $table.conditionKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get conditionValue => $composableBuilder(
    column: $table.conditionValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actionKind => $composableBuilder(
    column: $table.actionKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actionValue => $composableBuilder(
    column: $table.actionValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RulesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RulesTable> {
  $$RulesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RuleConditionKind, String>
  get conditionKind => $composableBuilder(
    column: $table.conditionKind,
    builder: (column) => column,
  );

  GeneratedColumn<String> get conditionValue => $composableBuilder(
    column: $table.conditionValue,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<RuleActionKind, String> get actionKind =>
      $composableBuilder(
        column: $table.actionKind,
        builder: (column) => column,
      );

  GeneratedColumn<String> get actionValue => $composableBuilder(
    column: $table.actionValue,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$RulesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RulesTable,
          Rule,
          $$RulesTableFilterComposer,
          $$RulesTableOrderingComposer,
          $$RulesTableAnnotationComposer,
          $$RulesTableCreateCompanionBuilder,
          $$RulesTableUpdateCompanionBuilder,
          (Rule, BaseReferences<_$AppDatabase, $RulesTable, Rule>),
          Rule,
          PrefetchHooks Function()
        > {
  $$RulesTableTableManager(_$AppDatabase db, $RulesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RulesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RulesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RulesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<RuleConditionKind> conditionKind = const Value.absent(),
                Value<String> conditionValue = const Value.absent(),
                Value<RuleActionKind> actionKind = const Value.absent(),
                Value<String> actionValue = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RulesCompanion(
                id: id,
                conditionKind: conditionKind,
                conditionValue: conditionValue,
                actionKind: actionKind,
                actionValue: actionValue,
                enabled: enabled,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required RuleConditionKind conditionKind,
                required String conditionValue,
                required RuleActionKind actionKind,
                required String actionValue,
                Value<bool> enabled = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RulesCompanion.insert(
                id: id,
                conditionKind: conditionKind,
                conditionValue: conditionValue,
                actionKind: actionKind,
                actionValue: actionValue,
                enabled: enabled,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RulesTable, Rule>(table),
                  BaseReferences<_$AppDatabase, $RulesTable, Rule>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RulesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RulesTable,
      Rule,
      $$RulesTableFilterComposer,
      $$RulesTableOrderingComposer,
      $$RulesTableAnnotationComposer,
      $$RulesTableCreateCompanionBuilder,
      $$RulesTableUpdateCompanionBuilder,
      (Rule, BaseReferences<_$AppDatabase, $RulesTable, Rule>),
      Rule,
      PrefetchHooks Function()
    >;
typedef $$LinksTableCreateCompanionBuilder = LinksCompanion Function({
  required String fromId,
  required String toId,
  required LinkSource source,
  Value<String?> reason,
  Value<bool> rejected,
  Value<int> rowid,
});
typedef $$LinksTableUpdateCompanionBuilder = LinksCompanion Function({
  Value<String> fromId,
  Value<String> toId,
  Value<LinkSource> source,
  Value<String?> reason,
  Value<bool> rejected,
  Value<int> rowid,
});

class $$LinksTableFilterComposer extends Composer<_$AppDatabase, $LinksTable> {
  $$LinksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get fromId => $composableBuilder(
    column: $table.fromId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toId => $composableBuilder(
    column: $table.toId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<LinkSource, LinkSource, String> get source =>
      $composableBuilder(
        column: $table.source,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get rejected => $composableBuilder(
    column: $table.rejected,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LinksTableOrderingComposer
    extends Composer<_$AppDatabase, $LinksTable> {
  $$LinksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get fromId => $composableBuilder(
    column: $table.fromId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toId => $composableBuilder(
    column: $table.toId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get rejected => $composableBuilder(
    column: $table.rejected,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LinksTableAnnotationComposer
    extends Composer<_$AppDatabase, $LinksTable> {
  $$LinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get fromId =>
      $composableBuilder(column: $table.fromId, builder: (column) => column);

  GeneratedColumn<String> get toId =>
      $composableBuilder(column: $table.toId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LinkSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<bool> get rejected =>
      $composableBuilder(column: $table.rejected, builder: (column) => column);
}

class $$LinksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LinksTable,
          Link,
          $$LinksTableFilterComposer,
          $$LinksTableOrderingComposer,
          $$LinksTableAnnotationComposer,
          $$LinksTableCreateCompanionBuilder,
          $$LinksTableUpdateCompanionBuilder,
          (Link, BaseReferences<_$AppDatabase, $LinksTable, Link>),
          Link,
          PrefetchHooks Function()
        > {
  $$LinksTableTableManager(_$AppDatabase db, $LinksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LinksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LinksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> fromId = const Value.absent(),
                Value<String> toId = const Value.absent(),
                Value<LinkSource> source = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<bool> rejected = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LinksCompanion(
                fromId: fromId,
                toId: toId,
                source: source,
                reason: reason,
                rejected: rejected,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String fromId,
                required String toId,
                required LinkSource source,
                Value<String?> reason = const Value.absent(),
                Value<bool> rejected = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LinksCompanion.insert(
                fromId: fromId,
                toId: toId,
                source: source,
                reason: reason,
                rejected: rejected,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LinksTable, Link>(table),
                  BaseReferences<_$AppDatabase, $LinksTable, Link>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LinksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LinksTable,
      Link,
      $$LinksTableFilterComposer,
      $$LinksTableOrderingComposer,
      $$LinksTableAnnotationComposer,
      $$LinksTableCreateCompanionBuilder,
      $$LinksTableUpdateCompanionBuilder,
      (Link, BaseReferences<_$AppDatabase, $LinksTable, Link>),
      Link,
      PrefetchHooks Function()
    >;
typedef $$AiJobsTableCreateCompanionBuilder = AiJobsCompanion Function({
  required String itemId,
  required String kind,
  Value<int> attempts,
  required DateTime nextTryAt,
  Value<String?> lastError,
  Value<int> rowid,
});
typedef $$AiJobsTableUpdateCompanionBuilder = AiJobsCompanion Function({
  Value<String> itemId,
  Value<String> kind,
  Value<int> attempts,
  Value<DateTime> nextTryAt,
  Value<String?> lastError,
  Value<int> rowid,
});

class $$AiJobsTableFilterComposer
    extends Composer<_$AppDatabase, $AiJobsTable> {
  $$AiJobsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextTryAt => $composableBuilder(
    column: $table.nextTryAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AiJobsTableOrderingComposer
    extends Composer<_$AppDatabase, $AiJobsTable> {
  $$AiJobsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextTryAt => $composableBuilder(
    column: $table.nextTryAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AiJobsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AiJobsTable> {
  $$AiJobsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<DateTime> get nextTryAt =>
      $composableBuilder(column: $table.nextTryAt, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);
}

class $$AiJobsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AiJobsTable,
          AiJob,
          $$AiJobsTableFilterComposer,
          $$AiJobsTableOrderingComposer,
          $$AiJobsTableAnnotationComposer,
          $$AiJobsTableCreateCompanionBuilder,
          $$AiJobsTableUpdateCompanionBuilder,
          (AiJob, BaseReferences<_$AppDatabase, $AiJobsTable, AiJob>),
          AiJob,
          PrefetchHooks Function()
        > {
  $$AiJobsTableTableManager(_$AppDatabase db, $AiJobsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AiJobsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AiJobsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AiJobsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> itemId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<DateTime> nextTryAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AiJobsCompanion(
                itemId: itemId,
                kind: kind,
                attempts: attempts,
                nextTryAt: nextTryAt,
                lastError: lastError,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String itemId,
                required String kind,
                Value<int> attempts = const Value.absent(),
                required DateTime nextTryAt,
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AiJobsCompanion.insert(
                itemId: itemId,
                kind: kind,
                attempts: attempts,
                nextTryAt: nextTryAt,
                lastError: lastError,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AiJobsTable, AiJob>(table),
                  BaseReferences<_$AppDatabase, $AiJobsTable, AiJob>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AiJobsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AiJobsTable,
      AiJob,
      $$AiJobsTableFilterComposer,
      $$AiJobsTableOrderingComposer,
      $$AiJobsTableAnnotationComposer,
      $$AiJobsTableCreateCompanionBuilder,
      $$AiJobsTableUpdateCompanionBuilder,
      (AiJob, BaseReferences<_$AppDatabase, $AiJobsTable, AiJob>),
      AiJob,
      PrefetchHooks Function()
    >;
typedef $$AiLogTableCreateCompanionBuilder = AiLogCompanion Function({
  Value<int> id,
  required DateTime at,
  Value<String?> itemId,
  required String request,
  Value<String?> response,
  Value<String?> error,
});
typedef $$AiLogTableUpdateCompanionBuilder = AiLogCompanion Function({
  Value<int> id,
  Value<DateTime> at,
  Value<String?> itemId,
  Value<String> request,
  Value<String?> response,
  Value<String?> error,
});

class $$AiLogTableFilterComposer extends Composer<_$AppDatabase, $AiLogTable> {
  $$AiLogTableFilterComposer({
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

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get request => $composableBuilder(
    column: $table.request,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get response => $composableBuilder(
    column: $table.response,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AiLogTableOrderingComposer
    extends Composer<_$AppDatabase, $AiLogTable> {
  $$AiLogTableOrderingComposer({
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

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get request => $composableBuilder(
    column: $table.request,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get response => $composableBuilder(
    column: $table.response,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AiLogTableAnnotationComposer
    extends Composer<_$AppDatabase, $AiLogTable> {
  $$AiLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get request =>
      $composableBuilder(column: $table.request, builder: (column) => column);

  GeneratedColumn<String> get response =>
      $composableBuilder(column: $table.response, builder: (column) => column);

  GeneratedColumn<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => column);
}

class $$AiLogTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AiLogTable,
          AiLogData,
          $$AiLogTableFilterComposer,
          $$AiLogTableOrderingComposer,
          $$AiLogTableAnnotationComposer,
          $$AiLogTableCreateCompanionBuilder,
          $$AiLogTableUpdateCompanionBuilder,
          (AiLogData, BaseReferences<_$AppDatabase, $AiLogTable, AiLogData>),
          AiLogData,
          PrefetchHooks Function()
        > {
  $$AiLogTableTableManager(_$AppDatabase db, $AiLogTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AiLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AiLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AiLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<String?> itemId = const Value.absent(),
                Value<String> request = const Value.absent(),
                Value<String?> response = const Value.absent(),
                Value<String?> error = const Value.absent(),
              }) => AiLogCompanion(
                id: id,
                at: at,
                itemId: itemId,
                request: request,
                response: response,
                error: error,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime at,
                Value<String?> itemId = const Value.absent(),
                required String request,
                Value<String?> response = const Value.absent(),
                Value<String?> error = const Value.absent(),
              }) => AiLogCompanion.insert(
                id: id,
                at: at,
                itemId: itemId,
                request: request,
                response: response,
                error: error,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AiLogTable, AiLogData>(table),
                  BaseReferences<_$AppDatabase, $AiLogTable, AiLogData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AiLogTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AiLogTable,
      AiLogData,
      $$AiLogTableFilterComposer,
      $$AiLogTableOrderingComposer,
      $$AiLogTableAnnotationComposer,
      $$AiLogTableCreateCompanionBuilder,
      $$AiLogTableUpdateCompanionBuilder,
      (AiLogData, BaseReferences<_$AppDatabase, $AiLogTable, AiLogData>),
      AiLogData,
      PrefetchHooks Function()
    >;
typedef $$WordStatsTableCreateCompanionBuilder = WordStatsCompanion Function({
  required String word,
  required String targetKind,
  required String targetId,
  Value<int> count,
  Value<int> rowid,
});
typedef $$WordStatsTableUpdateCompanionBuilder = WordStatsCompanion Function({
  Value<String> word,
  Value<String> targetKind,
  Value<String> targetId,
  Value<int> count,
  Value<int> rowid,
});

class $$WordStatsTableFilterComposer
    extends Composer<_$AppDatabase, $WordStatsTable> {
  $$WordStatsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get word => $composableBuilder(
    column: $table.word,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetKind => $composableBuilder(
    column: $table.targetKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WordStatsTableOrderingComposer
    extends Composer<_$AppDatabase, $WordStatsTable> {
  $$WordStatsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get word => $composableBuilder(
    column: $table.word,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetKind => $composableBuilder(
    column: $table.targetKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WordStatsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WordStatsTable> {
  $$WordStatsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get word =>
      $composableBuilder(column: $table.word, builder: (column) => column);

  GeneratedColumn<String> get targetKind => $composableBuilder(
    column: $table.targetKind,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetId =>
      $composableBuilder(column: $table.targetId, builder: (column) => column);

  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);
}

class $$WordStatsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WordStatsTable,
          WordStat,
          $$WordStatsTableFilterComposer,
          $$WordStatsTableOrderingComposer,
          $$WordStatsTableAnnotationComposer,
          $$WordStatsTableCreateCompanionBuilder,
          $$WordStatsTableUpdateCompanionBuilder,
          (WordStat, BaseReferences<_$AppDatabase, $WordStatsTable, WordStat>),
          WordStat,
          PrefetchHooks Function()
        > {
  $$WordStatsTableTableManager(_$AppDatabase db, $WordStatsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordStatsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordStatsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordStatsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> word = const Value.absent(),
                Value<String> targetKind = const Value.absent(),
                Value<String> targetId = const Value.absent(),
                Value<int> count = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordStatsCompanion(
                word: word,
                targetKind: targetKind,
                targetId: targetId,
                count: count,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String word,
                required String targetKind,
                required String targetId,
                Value<int> count = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordStatsCompanion.insert(
                word: word,
                targetKind: targetKind,
                targetId: targetId,
                count: count,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WordStatsTable, WordStat>(table),
                  BaseReferences<_$AppDatabase, $WordStatsTable, WordStat>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WordStatsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WordStatsTable,
      WordStat,
      $$WordStatsTableFilterComposer,
      $$WordStatsTableOrderingComposer,
      $$WordStatsTableAnnotationComposer,
      $$WordStatsTableCreateCompanionBuilder,
      $$WordStatsTableUpdateCompanionBuilder,
      (WordStat, BaseReferences<_$AppDatabase, $WordStatsTable, WordStat>),
      WordStat,
      PrefetchHooks Function()
    >;
typedef $$CorrectionsTableCreateCompanionBuilder =
    CorrectionsCompanion Function({
      required String id,
      required String itemId,
      Value<String?> fromFolderId,
      required String toFolderId,
      required DateTime at,
      Value<int> rowid,
    });
typedef $$CorrectionsTableUpdateCompanionBuilder =
    CorrectionsCompanion Function({
      Value<String> id,
      Value<String> itemId,
      Value<String?> fromFolderId,
      Value<String> toFolderId,
      Value<DateTime> at,
      Value<int> rowid,
    });

class $$CorrectionsTableFilterComposer
    extends Composer<_$AppDatabase, $CorrectionsTable> {
  $$CorrectionsTableFilterComposer({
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

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromFolderId => $composableBuilder(
    column: $table.fromFolderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toFolderId => $composableBuilder(
    column: $table.toFolderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CorrectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $CorrectionsTable> {
  $$CorrectionsTableOrderingComposer({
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

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromFolderId => $composableBuilder(
    column: $table.fromFolderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toFolderId => $composableBuilder(
    column: $table.toFolderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CorrectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CorrectionsTable> {
  $$CorrectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get fromFolderId => $composableBuilder(
    column: $table.fromFolderId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get toFolderId => $composableBuilder(
    column: $table.toFolderId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);
}

class $$CorrectionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CorrectionsTable,
          Correction,
          $$CorrectionsTableFilterComposer,
          $$CorrectionsTableOrderingComposer,
          $$CorrectionsTableAnnotationComposer,
          $$CorrectionsTableCreateCompanionBuilder,
          $$CorrectionsTableUpdateCompanionBuilder,
          (
            Correction,
            BaseReferences<_$AppDatabase, $CorrectionsTable, Correction>,
          ),
          Correction,
          PrefetchHooks Function()
        > {
  $$CorrectionsTableTableManager(_$AppDatabase db, $CorrectionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CorrectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CorrectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CorrectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<String?> fromFolderId = const Value.absent(),
                Value<String> toFolderId = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CorrectionsCompanion(
                id: id,
                itemId: itemId,
                fromFolderId: fromFolderId,
                toFolderId: toFolderId,
                at: at,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String itemId,
                Value<String?> fromFolderId = const Value.absent(),
                required String toFolderId,
                required DateTime at,
                Value<int> rowid = const Value.absent(),
              }) => CorrectionsCompanion.insert(
                id: id,
                itemId: itemId,
                fromFolderId: fromFolderId,
                toFolderId: toFolderId,
                at: at,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CorrectionsTable, Correction>(table),
                  BaseReferences<_$AppDatabase, $CorrectionsTable, Correction>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CorrectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CorrectionsTable,
      Correction,
      $$CorrectionsTableFilterComposer,
      $$CorrectionsTableOrderingComposer,
      $$CorrectionsTableAnnotationComposer,
      $$CorrectionsTableCreateCompanionBuilder,
      $$CorrectionsTableUpdateCompanionBuilder,
      (
        Correction,
        BaseReferences<_$AppDatabase, $CorrectionsTable, Correction>,
      ),
      Correction,
      PrefetchHooks Function()
    >;
typedef $$CanvasPositionsTableCreateCompanionBuilder =
    CanvasPositionsCompanion Function({
      required String folderId,
      required String itemId,
      required double x,
      required double y,
      required double width,
      Value<int> rowid,
    });
typedef $$CanvasPositionsTableUpdateCompanionBuilder =
    CanvasPositionsCompanion Function({
      Value<String> folderId,
      Value<String> itemId,
      Value<double> x,
      Value<double> y,
      Value<double> width,
      Value<int> rowid,
    });

class $$CanvasPositionsTableFilterComposer
    extends Composer<_$AppDatabase, $CanvasPositionsTable> {
  $$CanvasPositionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get folderId => $composableBuilder(
    column: $table.folderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get x => $composableBuilder(
    column: $table.x,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get y => $composableBuilder(
    column: $table.y,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CanvasPositionsTableOrderingComposer
    extends Composer<_$AppDatabase, $CanvasPositionsTable> {
  $$CanvasPositionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get folderId => $composableBuilder(
    column: $table.folderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get x => $composableBuilder(
    column: $table.x,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get y => $composableBuilder(
    column: $table.y,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CanvasPositionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CanvasPositionsTable> {
  $$CanvasPositionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get folderId =>
      $composableBuilder(column: $table.folderId, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<double> get x =>
      $composableBuilder(column: $table.x, builder: (column) => column);

  GeneratedColumn<double> get y =>
      $composableBuilder(column: $table.y, builder: (column) => column);

  GeneratedColumn<double> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);
}

class $$CanvasPositionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CanvasPositionsTable,
          CanvasPosition,
          $$CanvasPositionsTableFilterComposer,
          $$CanvasPositionsTableOrderingComposer,
          $$CanvasPositionsTableAnnotationComposer,
          $$CanvasPositionsTableCreateCompanionBuilder,
          $$CanvasPositionsTableUpdateCompanionBuilder,
          (
            CanvasPosition,
            BaseReferences<
              _$AppDatabase,
              $CanvasPositionsTable,
              CanvasPosition
            >,
          ),
          CanvasPosition,
          PrefetchHooks Function()
        > {
  $$CanvasPositionsTableTableManager(
    _$AppDatabase db,
    $CanvasPositionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CanvasPositionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CanvasPositionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CanvasPositionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> folderId = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<double> x = const Value.absent(),
                Value<double> y = const Value.absent(),
                Value<double> width = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CanvasPositionsCompanion(
                folderId: folderId,
                itemId: itemId,
                x: x,
                y: y,
                width: width,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String folderId,
                required String itemId,
                required double x,
                required double y,
                required double width,
                Value<int> rowid = const Value.absent(),
              }) => CanvasPositionsCompanion.insert(
                folderId: folderId,
                itemId: itemId,
                x: x,
                y: y,
                width: width,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CanvasPositionsTable, CanvasPosition>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CanvasPositionsTable,
                    CanvasPosition
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CanvasPositionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CanvasPositionsTable,
      CanvasPosition,
      $$CanvasPositionsTableFilterComposer,
      $$CanvasPositionsTableOrderingComposer,
      $$CanvasPositionsTableAnnotationComposer,
      $$CanvasPositionsTableCreateCompanionBuilder,
      $$CanvasPositionsTableUpdateCompanionBuilder,
      (
        CanvasPosition,
        BaseReferences<_$AppDatabase, $CanvasPositionsTable, CanvasPosition>,
      ),
      CanvasPosition,
      PrefetchHooks Function()
    >;
typedef $$VaultQueueTableCreateCompanionBuilder = VaultQueueCompanion Function({
  required String target,
  Value<int> version,
  Value<int?> claimedUntil,
  Value<int> rowid,
});
typedef $$VaultQueueTableUpdateCompanionBuilder = VaultQueueCompanion Function({
  Value<String> target,
  Value<int> version,
  Value<int?> claimedUntil,
  Value<int> rowid,
});

class $$VaultQueueTableFilterComposer
    extends Composer<_$AppDatabase, $VaultQueueTable> {
  $$VaultQueueTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get claimedUntil => $composableBuilder(
    column: $table.claimedUntil,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VaultQueueTableOrderingComposer
    extends Composer<_$AppDatabase, $VaultQueueTable> {
  $$VaultQueueTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get claimedUntil => $composableBuilder(
    column: $table.claimedUntil,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VaultQueueTableAnnotationComposer
    extends Composer<_$AppDatabase, $VaultQueueTable> {
  $$VaultQueueTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get claimedUntil => $composableBuilder(
    column: $table.claimedUntil,
    builder: (column) => column,
  );
}

class $$VaultQueueTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VaultQueueTable,
          VaultQueueData,
          $$VaultQueueTableFilterComposer,
          $$VaultQueueTableOrderingComposer,
          $$VaultQueueTableAnnotationComposer,
          $$VaultQueueTableCreateCompanionBuilder,
          $$VaultQueueTableUpdateCompanionBuilder,
          (
            VaultQueueData,
            BaseReferences<_$AppDatabase, $VaultQueueTable, VaultQueueData>,
          ),
          VaultQueueData,
          PrefetchHooks Function()
        > {
  $$VaultQueueTableTableManager(_$AppDatabase db, $VaultQueueTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VaultQueueTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VaultQueueTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VaultQueueTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> target = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int?> claimedUntil = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VaultQueueCompanion(
                target: target,
                version: version,
                claimedUntil: claimedUntil,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String target,
                Value<int> version = const Value.absent(),
                Value<int?> claimedUntil = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VaultQueueCompanion.insert(
                target: target,
                version: version,
                claimedUntil: claimedUntil,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VaultQueueTable, VaultQueueData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $VaultQueueTable,
                    VaultQueueData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VaultQueueTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VaultQueueTable,
      VaultQueueData,
      $$VaultQueueTableFilterComposer,
      $$VaultQueueTableOrderingComposer,
      $$VaultQueueTableAnnotationComposer,
      $$VaultQueueTableCreateCompanionBuilder,
      $$VaultQueueTableUpdateCompanionBuilder,
      (
        VaultQueueData,
        BaseReferences<_$AppDatabase, $VaultQueueTable, VaultQueueData>,
      ),
      VaultQueueData,
      PrefetchHooks Function()
    >;
typedef $$VaultFilesTableCreateCompanionBuilder = VaultFilesCompanion Function({
  required String itemId,
  required String path,
  required int modified,
  required int size,
  Value<int> rowid,
});
typedef $$VaultFilesTableUpdateCompanionBuilder = VaultFilesCompanion Function({
  Value<String> itemId,
  Value<String> path,
  Value<int> modified,
  Value<int> size,
  Value<int> rowid,
});

class $$VaultFilesTableFilterComposer
    extends Composer<_$AppDatabase, $VaultFilesTable> {
  $$VaultFilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get modified => $composableBuilder(
    column: $table.modified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VaultFilesTableOrderingComposer
    extends Composer<_$AppDatabase, $VaultFilesTable> {
  $$VaultFilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get modified => $composableBuilder(
    column: $table.modified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VaultFilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $VaultFilesTable> {
  $$VaultFilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<int> get modified =>
      $composableBuilder(column: $table.modified, builder: (column) => column);

  GeneratedColumn<int> get size =>
      $composableBuilder(column: $table.size, builder: (column) => column);
}

class $$VaultFilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VaultFilesTable,
          VaultFile,
          $$VaultFilesTableFilterComposer,
          $$VaultFilesTableOrderingComposer,
          $$VaultFilesTableAnnotationComposer,
          $$VaultFilesTableCreateCompanionBuilder,
          $$VaultFilesTableUpdateCompanionBuilder,
          (
            VaultFile,
            BaseReferences<_$AppDatabase, $VaultFilesTable, VaultFile>,
          ),
          VaultFile,
          PrefetchHooks Function()
        > {
  $$VaultFilesTableTableManager(_$AppDatabase db, $VaultFilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VaultFilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VaultFilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VaultFilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> itemId = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<int> modified = const Value.absent(),
                Value<int> size = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VaultFilesCompanion(
                itemId: itemId,
                path: path,
                modified: modified,
                size: size,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String itemId,
                required String path,
                required int modified,
                required int size,
                Value<int> rowid = const Value.absent(),
              }) => VaultFilesCompanion.insert(
                itemId: itemId,
                path: path,
                modified: modified,
                size: size,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VaultFilesTable, VaultFile>(table),
                  BaseReferences<_$AppDatabase, $VaultFilesTable, VaultFile>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VaultFilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VaultFilesTable,
      VaultFile,
      $$VaultFilesTableFilterComposer,
      $$VaultFilesTableOrderingComposer,
      $$VaultFilesTableAnnotationComposer,
      $$VaultFilesTableCreateCompanionBuilder,
      $$VaultFilesTableUpdateCompanionBuilder,
      (VaultFile, BaseReferences<_$AppDatabase, $VaultFilesTable, VaultFile>),
      VaultFile,
      PrefetchHooks Function()
    >;
typedef $$VaultFlagsTableCreateCompanionBuilder = VaultFlagsCompanion Function({
  required String name,
  Value<String?> value,
  Value<int> rowid,
});
typedef $$VaultFlagsTableUpdateCompanionBuilder = VaultFlagsCompanion Function({
  Value<String> name,
  Value<String?> value,
  Value<int> rowid,
});

class $$VaultFlagsTableFilterComposer
    extends Composer<_$AppDatabase, $VaultFlagsTable> {
  $$VaultFlagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VaultFlagsTableOrderingComposer
    extends Composer<_$AppDatabase, $VaultFlagsTable> {
  $$VaultFlagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VaultFlagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VaultFlagsTable> {
  $$VaultFlagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$VaultFlagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VaultFlagsTable,
          VaultFlag,
          $$VaultFlagsTableFilterComposer,
          $$VaultFlagsTableOrderingComposer,
          $$VaultFlagsTableAnnotationComposer,
          $$VaultFlagsTableCreateCompanionBuilder,
          $$VaultFlagsTableUpdateCompanionBuilder,
          (
            VaultFlag,
            BaseReferences<_$AppDatabase, $VaultFlagsTable, VaultFlag>,
          ),
          VaultFlag,
          PrefetchHooks Function()
        > {
  $$VaultFlagsTableTableManager(_$AppDatabase db, $VaultFlagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VaultFlagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VaultFlagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VaultFlagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> name = const Value.absent(),
            Value<String?> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => VaultFlagsCompanion(name: name, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String name,
                Value<String?> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VaultFlagsCompanion.insert(
                name: name,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VaultFlagsTable, VaultFlag>(table),
                  BaseReferences<_$AppDatabase, $VaultFlagsTable, VaultFlag>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VaultFlagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VaultFlagsTable,
      VaultFlag,
      $$VaultFlagsTableFilterComposer,
      $$VaultFlagsTableOrderingComposer,
      $$VaultFlagsTableAnnotationComposer,
      $$VaultFlagsTableCreateCompanionBuilder,
      $$VaultFlagsTableUpdateCompanionBuilder,
      (VaultFlag, BaseReferences<_$AppDatabase, $VaultFlagsTable, VaultFlag>),
      VaultFlag,
      PrefetchHooks Function()
    >;
typedef $$PlacesTableCreateCompanionBuilder = PlacesCompanion Function({
  required String id,
  required PlaceKind kind,
  Value<String?> label,
  Value<String?> icon,
  required String name,
  required double latitude,
  required double longitude,
  Value<int> radius,
  Value<String?> wifi,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$PlacesTableUpdateCompanionBuilder = PlacesCompanion Function({
  Value<String> id,
  Value<PlaceKind> kind,
  Value<String?> label,
  Value<String?> icon,
  Value<String> name,
  Value<double> latitude,
  Value<double> longitude,
  Value<int> radius,
  Value<String?> wifi,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$PlacesTableFilterComposer
    extends Composer<_$AppDatabase, $PlacesTable> {
  $$PlacesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<PlaceKind, PlaceKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get radius => $composableBuilder(
    column: $table.radius,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wifi => $composableBuilder(
    column: $table.wifi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlacesTableOrderingComposer
    extends Composer<_$AppDatabase, $PlacesTable> {
  $$PlacesTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get radius => $composableBuilder(
    column: $table.radius,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wifi => $composableBuilder(
    column: $table.wifi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlacesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlacesTable> {
  $$PlacesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PlaceKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<int> get radius =>
      $composableBuilder(column: $table.radius, builder: (column) => column);

  GeneratedColumn<String> get wifi =>
      $composableBuilder(column: $table.wifi, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PlacesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlacesTable,
          Place,
          $$PlacesTableFilterComposer,
          $$PlacesTableOrderingComposer,
          $$PlacesTableAnnotationComposer,
          $$PlacesTableCreateCompanionBuilder,
          $$PlacesTableUpdateCompanionBuilder,
          (Place, BaseReferences<_$AppDatabase, $PlacesTable, Place>),
          Place,
          PrefetchHooks Function()
        > {
  $$PlacesTableTableManager(_$AppDatabase db, $PlacesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlacesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlacesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlacesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<PlaceKind> kind = const Value.absent(),
                Value<String?> label = const Value.absent(),
                Value<String?> icon = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<int> radius = const Value.absent(),
                Value<String?> wifi = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlacesCompanion(
                id: id,
                kind: kind,
                label: label,
                icon: icon,
                name: name,
                latitude: latitude,
                longitude: longitude,
                radius: radius,
                wifi: wifi,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required PlaceKind kind,
                Value<String?> label = const Value.absent(),
                Value<String?> icon = const Value.absent(),
                required String name,
                required double latitude,
                required double longitude,
                Value<int> radius = const Value.absent(),
                Value<String?> wifi = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => PlacesCompanion.insert(
                id: id,
                kind: kind,
                label: label,
                icon: icon,
                name: name,
                latitude: latitude,
                longitude: longitude,
                radius: radius,
                wifi: wifi,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlacesTable, Place>(table),
                  BaseReferences<_$AppDatabase, $PlacesTable, Place>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlacesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlacesTable,
      Place,
      $$PlacesTableFilterComposer,
      $$PlacesTableOrderingComposer,
      $$PlacesTableAnnotationComposer,
      $$PlacesTableCreateCompanionBuilder,
      $$PlacesTableUpdateCompanionBuilder,
      (Place, BaseReferences<_$AppDatabase, $PlacesTable, Place>),
      Place,
      PrefetchHooks Function()
    >;
typedef $$HighlightsTableCreateCompanionBuilder = HighlightsCompanion Function({
  required String id,
  required String itemId,
  required String quote,
  Value<String?> note,
  Value<int> position,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$HighlightsTableUpdateCompanionBuilder = HighlightsCompanion Function({
  Value<String> id,
  Value<String> itemId,
  Value<String> quote,
  Value<String?> note,
  Value<int> position,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$HighlightsTableFilterComposer
    extends Composer<_$AppDatabase, $HighlightsTable> {
  $$HighlightsTableFilterComposer({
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

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quote => $composableBuilder(
    column: $table.quote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HighlightsTableOrderingComposer
    extends Composer<_$AppDatabase, $HighlightsTable> {
  $$HighlightsTableOrderingComposer({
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

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quote => $composableBuilder(
    column: $table.quote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HighlightsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HighlightsTable> {
  $$HighlightsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get quote =>
      $composableBuilder(column: $table.quote, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$HighlightsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HighlightsTable,
          Highlight,
          $$HighlightsTableFilterComposer,
          $$HighlightsTableOrderingComposer,
          $$HighlightsTableAnnotationComposer,
          $$HighlightsTableCreateCompanionBuilder,
          $$HighlightsTableUpdateCompanionBuilder,
          (
            Highlight,
            BaseReferences<_$AppDatabase, $HighlightsTable, Highlight>,
          ),
          Highlight,
          PrefetchHooks Function()
        > {
  $$HighlightsTableTableManager(_$AppDatabase db, $HighlightsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HighlightsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HighlightsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HighlightsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<String> quote = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HighlightsCompanion(
                id: id,
                itemId: itemId,
                quote: quote,
                note: note,
                position: position,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String itemId,
                required String quote,
                Value<String?> note = const Value.absent(),
                Value<int> position = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => HighlightsCompanion.insert(
                id: id,
                itemId: itemId,
                quote: quote,
                note: note,
                position: position,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HighlightsTable, Highlight>(table),
                  BaseReferences<_$AppDatabase, $HighlightsTable, Highlight>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HighlightsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HighlightsTable,
      Highlight,
      $$HighlightsTableFilterComposer,
      $$HighlightsTableOrderingComposer,
      $$HighlightsTableAnnotationComposer,
      $$HighlightsTableCreateCompanionBuilder,
      $$HighlightsTableUpdateCompanionBuilder,
      (Highlight, BaseReferences<_$AppDatabase, $HighlightsTable, Highlight>),
      Highlight,
      PrefetchHooks Function()
    >;
typedef $$NoteVersionsTableCreateCompanionBuilder =
    NoteVersionsCompanion Function({
      required String id,
      required String itemId,
      required String title,
      required String body,
      required DateTime savedAt,
      Value<int> rowid,
    });
typedef $$NoteVersionsTableUpdateCompanionBuilder =
    NoteVersionsCompanion Function({
      Value<String> id,
      Value<String> itemId,
      Value<String> title,
      Value<String> body,
      Value<DateTime> savedAt,
      Value<int> rowid,
    });

class $$NoteVersionsTableFilterComposer
    extends Composer<_$AppDatabase, $NoteVersionsTable> {
  $$NoteVersionsTableFilterComposer({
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

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NoteVersionsTableOrderingComposer
    extends Composer<_$AppDatabase, $NoteVersionsTable> {
  $$NoteVersionsTableOrderingComposer({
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

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NoteVersionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NoteVersionsTable> {
  $$NoteVersionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);
}

class $$NoteVersionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NoteVersionsTable,
          NoteVersion,
          $$NoteVersionsTableFilterComposer,
          $$NoteVersionsTableOrderingComposer,
          $$NoteVersionsTableAnnotationComposer,
          $$NoteVersionsTableCreateCompanionBuilder,
          $$NoteVersionsTableUpdateCompanionBuilder,
          (
            NoteVersion,
            BaseReferences<_$AppDatabase, $NoteVersionsTable, NoteVersion>,
          ),
          NoteVersion,
          PrefetchHooks Function()
        > {
  $$NoteVersionsTableTableManager(_$AppDatabase db, $NoteVersionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NoteVersionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NoteVersionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NoteVersionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<DateTime> savedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NoteVersionsCompanion(
                id: id,
                itemId: itemId,
                title: title,
                body: body,
                savedAt: savedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String itemId,
                required String title,
                required String body,
                required DateTime savedAt,
                Value<int> rowid = const Value.absent(),
              }) => NoteVersionsCompanion.insert(
                id: id,
                itemId: itemId,
                title: title,
                body: body,
                savedAt: savedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NoteVersionsTable, NoteVersion>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $NoteVersionsTable,
                    NoteVersion
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NoteVersionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NoteVersionsTable,
      NoteVersion,
      $$NoteVersionsTableFilterComposer,
      $$NoteVersionsTableOrderingComposer,
      $$NoteVersionsTableAnnotationComposer,
      $$NoteVersionsTableCreateCompanionBuilder,
      $$NoteVersionsTableUpdateCompanionBuilder,
      (
        NoteVersion,
        BaseReferences<_$AppDatabase, $NoteVersionsTable, NoteVersion>,
      ),
      NoteVersion,
      PrefetchHooks Function()
    >;
typedef $$SmartFoldersTableCreateCompanionBuilder =
    SmartFoldersCompanion Function({
      required String id,
      required String name,
      required String query,
      Value<String> icon,
      Value<String?> color,
      Value<int> sortOrder,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$SmartFoldersTableUpdateCompanionBuilder =
    SmartFoldersCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> query,
      Value<String> icon,
      Value<String?> color,
      Value<int> sortOrder,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$SmartFoldersTableFilterComposer
    extends Composer<_$AppDatabase, $SmartFoldersTable> {
  $$SmartFoldersTableFilterComposer({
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

  ColumnFilters<String> get query => $composableBuilder(
    column: $table.query,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SmartFoldersTableOrderingComposer
    extends Composer<_$AppDatabase, $SmartFoldersTable> {
  $$SmartFoldersTableOrderingComposer({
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

  ColumnOrderings<String> get query => $composableBuilder(
    column: $table.query,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SmartFoldersTableAnnotationComposer
    extends Composer<_$AppDatabase, $SmartFoldersTable> {
  $$SmartFoldersTableAnnotationComposer({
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

  GeneratedColumn<String> get query =>
      $composableBuilder(column: $table.query, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SmartFoldersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SmartFoldersTable,
          SmartFolder,
          $$SmartFoldersTableFilterComposer,
          $$SmartFoldersTableOrderingComposer,
          $$SmartFoldersTableAnnotationComposer,
          $$SmartFoldersTableCreateCompanionBuilder,
          $$SmartFoldersTableUpdateCompanionBuilder,
          (
            SmartFolder,
            BaseReferences<_$AppDatabase, $SmartFoldersTable, SmartFolder>,
          ),
          SmartFolder,
          PrefetchHooks Function()
        > {
  $$SmartFoldersTableTableManager(_$AppDatabase db, $SmartFoldersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SmartFoldersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SmartFoldersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SmartFoldersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> query = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<String?> color = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SmartFoldersCompanion(
                id: id,
                name: name,
                query: query,
                icon: icon,
                color: color,
                sortOrder: sortOrder,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String query,
                Value<String> icon = const Value.absent(),
                Value<String?> color = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => SmartFoldersCompanion.insert(
                id: id,
                name: name,
                query: query,
                icon: icon,
                color: color,
                sortOrder: sortOrder,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SmartFoldersTable, SmartFolder>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SmartFoldersTable,
                    SmartFolder
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SmartFoldersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SmartFoldersTable,
      SmartFolder,
      $$SmartFoldersTableFilterComposer,
      $$SmartFoldersTableOrderingComposer,
      $$SmartFoldersTableAnnotationComposer,
      $$SmartFoldersTableCreateCompanionBuilder,
      $$SmartFoldersTableUpdateCompanionBuilder,
      (
        SmartFolder,
        BaseReferences<_$AppDatabase, $SmartFoldersTable, SmartFolder>,
      ),
      SmartFolder,
      PrefetchHooks Function()
    >;
typedef $$RuleHitsTableCreateCompanionBuilder = RuleHitsCompanion Function({
  required String itemId,
  required String ruleId,
  Value<int> rowid,
});
typedef $$RuleHitsTableUpdateCompanionBuilder = RuleHitsCompanion Function({
  Value<String> itemId,
  Value<String> ruleId,
  Value<int> rowid,
});

class $$RuleHitsTableFilterComposer
    extends Composer<_$AppDatabase, $RuleHitsTable> {
  $$RuleHitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ruleId => $composableBuilder(
    column: $table.ruleId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RuleHitsTableOrderingComposer
    extends Composer<_$AppDatabase, $RuleHitsTable> {
  $$RuleHitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleId => $composableBuilder(
    column: $table.ruleId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RuleHitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RuleHitsTable> {
  $$RuleHitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get ruleId =>
      $composableBuilder(column: $table.ruleId, builder: (column) => column);
}

class $$RuleHitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RuleHitsTable,
          RuleHit,
          $$RuleHitsTableFilterComposer,
          $$RuleHitsTableOrderingComposer,
          $$RuleHitsTableAnnotationComposer,
          $$RuleHitsTableCreateCompanionBuilder,
          $$RuleHitsTableUpdateCompanionBuilder,
          (RuleHit, BaseReferences<_$AppDatabase, $RuleHitsTable, RuleHit>),
          RuleHit,
          PrefetchHooks Function()
        > {
  $$RuleHitsTableTableManager(_$AppDatabase db, $RuleHitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RuleHitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RuleHitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RuleHitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> itemId = const Value.absent(),
            Value<String> ruleId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => RuleHitsCompanion(itemId: itemId, ruleId: ruleId, rowid: rowid),
          createCompanionCallback:
              ({
                required String itemId,
                required String ruleId,
                Value<int> rowid = const Value.absent(),
              }) => RuleHitsCompanion.insert(
                itemId: itemId,
                ruleId: ruleId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RuleHitsTable, RuleHit>(table),
                  BaseReferences<_$AppDatabase, $RuleHitsTable, RuleHit>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RuleHitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RuleHitsTable,
      RuleHit,
      $$RuleHitsTableFilterComposer,
      $$RuleHitsTableOrderingComposer,
      $$RuleHitsTableAnnotationComposer,
      $$RuleHitsTableCreateCompanionBuilder,
      $$RuleHitsTableUpdateCompanionBuilder,
      (RuleHit, BaseReferences<_$AppDatabase, $RuleHitsTable, RuleHit>),
      RuleHit,
      PrefetchHooks Function()
    >;
typedef $$SyncEntriesTableCreateCompanionBuilder =
    SyncEntriesCompanion Function({
      required String file,
      required String path,
      required int rev,
      required String hash,
      required int size,
      required int mtime,
      Value<int> rowid,
    });
typedef $$SyncEntriesTableUpdateCompanionBuilder =
    SyncEntriesCompanion Function({
      Value<String> file,
      Value<String> path,
      Value<int> rev,
      Value<String> hash,
      Value<int> size,
      Value<int> mtime,
      Value<int> rowid,
    });

class $$SyncEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SyncEntriesTable> {
  $$SyncEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get file => $composableBuilder(
    column: $table.file,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rev => $composableBuilder(
    column: $table.rev,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hash => $composableBuilder(
    column: $table.hash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mtime => $composableBuilder(
    column: $table.mtime,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncEntriesTable> {
  $$SyncEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get file => $composableBuilder(
    column: $table.file,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rev => $composableBuilder(
    column: $table.rev,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hash => $composableBuilder(
    column: $table.hash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mtime => $composableBuilder(
    column: $table.mtime,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncEntriesTable> {
  $$SyncEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get file =>
      $composableBuilder(column: $table.file, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<int> get rev =>
      $composableBuilder(column: $table.rev, builder: (column) => column);

  GeneratedColumn<String> get hash =>
      $composableBuilder(column: $table.hash, builder: (column) => column);

  GeneratedColumn<int> get size =>
      $composableBuilder(column: $table.size, builder: (column) => column);

  GeneratedColumn<int> get mtime =>
      $composableBuilder(column: $table.mtime, builder: (column) => column);
}

class $$SyncEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncEntriesTable,
          SyncEntry,
          $$SyncEntriesTableFilterComposer,
          $$SyncEntriesTableOrderingComposer,
          $$SyncEntriesTableAnnotationComposer,
          $$SyncEntriesTableCreateCompanionBuilder,
          $$SyncEntriesTableUpdateCompanionBuilder,
          (
            SyncEntry,
            BaseReferences<_$AppDatabase, $SyncEntriesTable, SyncEntry>,
          ),
          SyncEntry,
          PrefetchHooks Function()
        > {
  $$SyncEntriesTableTableManager(_$AppDatabase db, $SyncEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> file = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<int> rev = const Value.absent(),
                Value<String> hash = const Value.absent(),
                Value<int> size = const Value.absent(),
                Value<int> mtime = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncEntriesCompanion(
                file: file,
                path: path,
                rev: rev,
                hash: hash,
                size: size,
                mtime: mtime,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String file,
                required String path,
                required int rev,
                required String hash,
                required int size,
                required int mtime,
                Value<int> rowid = const Value.absent(),
              }) => SyncEntriesCompanion.insert(
                file: file,
                path: path,
                rev: rev,
                hash: hash,
                size: size,
                mtime: mtime,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncEntriesTable, SyncEntry>(table),
                  BaseReferences<_$AppDatabase, $SyncEntriesTable, SyncEntry>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncEntriesTable,
      SyncEntry,
      $$SyncEntriesTableFilterComposer,
      $$SyncEntriesTableOrderingComposer,
      $$SyncEntriesTableAnnotationComposer,
      $$SyncEntriesTableCreateCompanionBuilder,
      $$SyncEntriesTableUpdateCompanionBuilder,
      (SyncEntry, BaseReferences<_$AppDatabase, $SyncEntriesTable, SyncEntry>),
      SyncEntry,
      PrefetchHooks Function()
    >;
typedef $$SyncShadowsTableCreateCompanionBuilder =
    SyncShadowsCompanion Function({
      required String file,
      required String body,
      Value<int> rowid,
    });
typedef $$SyncShadowsTableUpdateCompanionBuilder =
    SyncShadowsCompanion Function({
      Value<String> file,
      Value<String> body,
      Value<int> rowid,
    });

class $$SyncShadowsTableFilterComposer
    extends Composer<_$AppDatabase, $SyncShadowsTable> {
  $$SyncShadowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get file => $composableBuilder(
    column: $table.file,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncShadowsTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncShadowsTable> {
  $$SyncShadowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get file => $composableBuilder(
    column: $table.file,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncShadowsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncShadowsTable> {
  $$SyncShadowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get file =>
      $composableBuilder(column: $table.file, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);
}

class $$SyncShadowsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncShadowsTable,
          SyncShadow,
          $$SyncShadowsTableFilterComposer,
          $$SyncShadowsTableOrderingComposer,
          $$SyncShadowsTableAnnotationComposer,
          $$SyncShadowsTableCreateCompanionBuilder,
          $$SyncShadowsTableUpdateCompanionBuilder,
          (
            SyncShadow,
            BaseReferences<_$AppDatabase, $SyncShadowsTable, SyncShadow>,
          ),
          SyncShadow,
          PrefetchHooks Function()
        > {
  $$SyncShadowsTableTableManager(_$AppDatabase db, $SyncShadowsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncShadowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncShadowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncShadowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> file = const Value.absent(),
            Value<String> body = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SyncShadowsCompanion(file: file, body: body, rowid: rowid),
          createCompanionCallback:
              ({
                required String file,
                required String body,
                Value<int> rowid = const Value.absent(),
              }) => SyncShadowsCompanion.insert(
                file: file,
                body: body,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncShadowsTable, SyncShadow>(table),
                  BaseReferences<_$AppDatabase, $SyncShadowsTable, SyncShadow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncShadowsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncShadowsTable,
      SyncShadow,
      $$SyncShadowsTableFilterComposer,
      $$SyncShadowsTableOrderingComposer,
      $$SyncShadowsTableAnnotationComposer,
      $$SyncShadowsTableCreateCompanionBuilder,
      $$SyncShadowsTableUpdateCompanionBuilder,
      (
        SyncShadow,
        BaseReferences<_$AppDatabase, $SyncShadowsTable, SyncShadow>,
      ),
      SyncShadow,
      PrefetchHooks Function()
    >;
typedef $$ShareLinksTableCreateCompanionBuilder = ShareLinksCompanion Function({
  required String shareId,
  required String path,
  required Uint8List shareKeyEnc,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$ShareLinksTableUpdateCompanionBuilder = ShareLinksCompanion Function({
  Value<String> shareId,
  Value<String> path,
  Value<Uint8List> shareKeyEnc,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$ShareLinksTableFilterComposer
    extends Composer<_$AppDatabase, $ShareLinksTable> {
  $$ShareLinksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get shareId => $composableBuilder(
    column: $table.shareId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get shareKeyEnc => $composableBuilder(
    column: $table.shareKeyEnc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ShareLinksTableOrderingComposer
    extends Composer<_$AppDatabase, $ShareLinksTable> {
  $$ShareLinksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get shareId => $composableBuilder(
    column: $table.shareId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get shareKeyEnc => $composableBuilder(
    column: $table.shareKeyEnc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ShareLinksTableAnnotationComposer
    extends Composer<_$AppDatabase, $ShareLinksTable> {
  $$ShareLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get shareId =>
      $composableBuilder(column: $table.shareId, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<Uint8List> get shareKeyEnc => $composableBuilder(
    column: $table.shareKeyEnc,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ShareLinksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ShareLinksTable,
          ShareLink,
          $$ShareLinksTableFilterComposer,
          $$ShareLinksTableOrderingComposer,
          $$ShareLinksTableAnnotationComposer,
          $$ShareLinksTableCreateCompanionBuilder,
          $$ShareLinksTableUpdateCompanionBuilder,
          (
            ShareLink,
            BaseReferences<_$AppDatabase, $ShareLinksTable, ShareLink>,
          ),
          ShareLink,
          PrefetchHooks Function()
        > {
  $$ShareLinksTableTableManager(_$AppDatabase db, $ShareLinksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ShareLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ShareLinksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ShareLinksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> shareId = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<Uint8List> shareKeyEnc = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ShareLinksCompanion(
                shareId: shareId,
                path: path,
                shareKeyEnc: shareKeyEnc,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String shareId,
                required String path,
                required Uint8List shareKeyEnc,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ShareLinksCompanion.insert(
                shareId: shareId,
                path: path,
                shareKeyEnc: shareKeyEnc,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ShareLinksTable, ShareLink>(table),
                  BaseReferences<_$AppDatabase, $ShareLinksTable, ShareLink>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ShareLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ShareLinksTable,
      ShareLink,
      $$ShareLinksTableFilterComposer,
      $$ShareLinksTableOrderingComposer,
      $$ShareLinksTableAnnotationComposer,
      $$ShareLinksTableCreateCompanionBuilder,
      $$ShareLinksTableUpdateCompanionBuilder,
      (ShareLink, BaseReferences<_$AppDatabase, $ShareLinksTable, ShareLink>),
      ShareLink,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ItemsTableTableManager get items =>
      $$ItemsTableTableManager(_db, _db.items);
  $$AttachmentsTableTableManager get attachments =>
      $$AttachmentsTableTableManager(_db, _db.attachments);
  $$FileJobsTableTableManager get fileJobs =>
      $$FileJobsTableTableManager(_db, _db.fileJobs);
  $$FactsTableTableManager get facts =>
      $$FactsTableTableManager(_db, _db.facts);
  $$ExtractorRunsTableTableManager get extractorRuns =>
      $$ExtractorRunsTableTableManager(_db, _db.extractorRuns);
  $$FoldersTableTableManager get folders =>
      $$FoldersTableTableManager(_db, _db.folders);
  $$TagsTableTableManager get tags => $$TagsTableTableManager(_db, _db.tags);
  $$ItemTagsTableTableManager get itemTags =>
      $$ItemTagsTableTableManager(_db, _db.itemTags);
  $$RulesTableTableManager get rules =>
      $$RulesTableTableManager(_db, _db.rules);
  $$LinksTableTableManager get links =>
      $$LinksTableTableManager(_db, _db.links);
  $$AiJobsTableTableManager get aiJobs =>
      $$AiJobsTableTableManager(_db, _db.aiJobs);
  $$AiLogTableTableManager get aiLog =>
      $$AiLogTableTableManager(_db, _db.aiLog);
  $$WordStatsTableTableManager get wordStats =>
      $$WordStatsTableTableManager(_db, _db.wordStats);
  $$CorrectionsTableTableManager get corrections =>
      $$CorrectionsTableTableManager(_db, _db.corrections);
  $$CanvasPositionsTableTableManager get canvasPositions =>
      $$CanvasPositionsTableTableManager(_db, _db.canvasPositions);
  $$VaultQueueTableTableManager get vaultQueue =>
      $$VaultQueueTableTableManager(_db, _db.vaultQueue);
  $$VaultFilesTableTableManager get vaultFiles =>
      $$VaultFilesTableTableManager(_db, _db.vaultFiles);
  $$VaultFlagsTableTableManager get vaultFlags =>
      $$VaultFlagsTableTableManager(_db, _db.vaultFlags);
  $$PlacesTableTableManager get places =>
      $$PlacesTableTableManager(_db, _db.places);
  $$HighlightsTableTableManager get highlights =>
      $$HighlightsTableTableManager(_db, _db.highlights);
  $$NoteVersionsTableTableManager get noteVersions =>
      $$NoteVersionsTableTableManager(_db, _db.noteVersions);
  $$SmartFoldersTableTableManager get smartFolders =>
      $$SmartFoldersTableTableManager(_db, _db.smartFolders);
  $$RuleHitsTableTableManager get ruleHits =>
      $$RuleHitsTableTableManager(_db, _db.ruleHits);
  $$SyncEntriesTableTableManager get syncEntries =>
      $$SyncEntriesTableTableManager(_db, _db.syncEntries);
  $$SyncShadowsTableTableManager get syncShadows =>
      $$SyncShadowsTableTableManager(_db, _db.syncShadows);
  $$ShareLinksTableTableManager get shareLinks =>
      $$ShareLinksTableTableManager(_db, _db.shareLinks);
}
