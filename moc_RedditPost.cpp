/****************************************************************************
** Meta object code from reading C++ file 'RedditPost.h'
**
** Created by: The Qt Meta Object Compiler version 63 (Qt 4.8.6)
**
** WARNING! All changes made in this file will be lost!
*****************************************************************************/

#include "reddit/Models/RedditPost.h"
#if !defined(Q_MOC_OUTPUT_REVISION)
#error "The header file 'RedditPost.h' doesn't include <QObject>."
#elif Q_MOC_OUTPUT_REVISION != 63
#error "This file was generated using the moc from 4.8.6. It"
#error "cannot be used with the include files from this version of Qt."
#error "(The moc has changed too much.)"
#endif

QT_BEGIN_MOC_NAMESPACE
static const uint qt_meta_data_Reddit__RedditPost[] = {

 // content:
       6,       // revision
       0,       // classname
       0,    0, // classinfo
       1,   14, // methods
      31,   19, // properties
       0,    0, // enums/sets
       0,    0, // constructors
       0,       // flags
       1,       // signalCount

 // signals: signature, parameters, type, tag, flags
      20,   19,   19,   19, 0x05,

 // properties: name, type, flags
      37,   29, 0x0a095401,
      40,   29, 0x0a095401,
      45,   29, 0x0a095401,
      51,   29, 0x0a095401,
      58,   29, 0x0a095401,
      68,   29, 0x0a095401,
      93,   89, 0x02095401,
      99,   89, 0x02095401,
     107,   89, 0x02095401,
     117,   89, 0x02095401,
     140,  130, 0x10095401,
     150,   29, 0x0a095401,
     154,   29, 0x0a095401,
     164,   29, 0x0a095401,
     173,   29, 0x0a095401,
     183,   29, 0x0a095401,
     196,   29, 0x0a095401,
     206,   29, 0x0a095401,
     212,   29, 0x0a095401,
     223,   29, 0x0a095401,
     235,  230, 0x01095401,
     243,   29, 0x0a095401,
     252,  230, 0x01095401,
     259,  230, 0x01095401,
     267,  230, 0x01095401,
     276,  230, 0x01095401,
     287,  230, 0x01095401,
     298,   89, 0x02095401,
     307,  230, 0x01095401,
     329,  317, 0x0b095401,
     343,   89, 0x02095401,

       0        // eod
};

static const char qt_meta_stringdata_Reddit__RedditPost[] = {
    "Reddit::RedditPost\0\0loaded()\0QString\0"
    "id\0name\0title\0author\0subreddit\0"
    "subredditDisplayName\0int\0score\0upvotes\0"
    "downvotes\0commentCount\0QDateTime\0"
    "createdAt\0url\0permalink\0selfText\0"
    "thumbnail\0previewImage\0mediaType\0flair\0"
    "flairColor\0domain\0bool\0isVideo\0videoUrl\0"
    "isNSFW\0isSaved\0isLocked\0isStickied\0"
    "isArchived\0userVote\0isGallery\0QStringList\0"
    "galleryImages\0galleryCount\0"
};

void Reddit::RedditPost::qt_static_metacall(QObject *_o, QMetaObject::Call _c, int _id, void **_a)
{
    if (_c == QMetaObject::InvokeMetaMethod) {
        Q_ASSERT(staticMetaObject.cast(_o));
        RedditPost *_t = static_cast<RedditPost *>(_o);
        switch (_id) {
        case 0: _t->loaded(); break;
        default: ;
        }
    }
    Q_UNUSED(_a);
}

const QMetaObjectExtraData Reddit::RedditPost::staticMetaObjectExtraData = {
    0,  qt_static_metacall 
};

const QMetaObject Reddit::RedditPost::staticMetaObject = {
    { &QObject::staticMetaObject, qt_meta_stringdata_Reddit__RedditPost,
      qt_meta_data_Reddit__RedditPost, &staticMetaObjectExtraData }
};

#ifdef Q_NO_DATA_RELOCATION
const QMetaObject &Reddit::RedditPost::getStaticMetaObject() { return staticMetaObject; }
#endif //Q_NO_DATA_RELOCATION

const QMetaObject *Reddit::RedditPost::metaObject() const
{
    return QObject::d_ptr->metaObject ? QObject::d_ptr->metaObject : &staticMetaObject;
}

void *Reddit::RedditPost::qt_metacast(const char *_clname)
{
    if (!_clname) return 0;
    if (!strcmp(_clname, qt_meta_stringdata_Reddit__RedditPost))
        return static_cast<void*>(const_cast< RedditPost*>(this));
    return QObject::qt_metacast(_clname);
}

int Reddit::RedditPost::qt_metacall(QMetaObject::Call _c, int _id, void **_a)
{
    _id = QObject::qt_metacall(_c, _id, _a);
    if (_id < 0)
        return _id;
    if (_c == QMetaObject::InvokeMetaMethod) {
        if (_id < 1)
            qt_static_metacall(this, _c, _id, _a);
        _id -= 1;
    }
#ifndef QT_NO_PROPERTIES
      else if (_c == QMetaObject::ReadProperty) {
        void *_v = _a[0];
        switch (_id) {
        case 0: *reinterpret_cast< QString*>(_v) = id(); break;
        case 1: *reinterpret_cast< QString*>(_v) = name(); break;
        case 2: *reinterpret_cast< QString*>(_v) = title(); break;
        case 3: *reinterpret_cast< QString*>(_v) = author(); break;
        case 4: *reinterpret_cast< QString*>(_v) = subreddit(); break;
        case 5: *reinterpret_cast< QString*>(_v) = subredditDisplayName(); break;
        case 6: *reinterpret_cast< int*>(_v) = score(); break;
        case 7: *reinterpret_cast< int*>(_v) = upvotes(); break;
        case 8: *reinterpret_cast< int*>(_v) = downvotes(); break;
        case 9: *reinterpret_cast< int*>(_v) = commentCount(); break;
        case 10: *reinterpret_cast< QDateTime*>(_v) = createdAt(); break;
        case 11: *reinterpret_cast< QString*>(_v) = url(); break;
        case 12: *reinterpret_cast< QString*>(_v) = permalink(); break;
        case 13: *reinterpret_cast< QString*>(_v) = selfText(); break;
        case 14: *reinterpret_cast< QString*>(_v) = thumbnail(); break;
        case 15: *reinterpret_cast< QString*>(_v) = previewImage(); break;
        case 16: *reinterpret_cast< QString*>(_v) = mediaType(); break;
        case 17: *reinterpret_cast< QString*>(_v) = flair(); break;
        case 18: *reinterpret_cast< QString*>(_v) = flairColor(); break;
        case 19: *reinterpret_cast< QString*>(_v) = domain(); break;
        case 20: *reinterpret_cast< bool*>(_v) = isVideo(); break;
        case 21: *reinterpret_cast< QString*>(_v) = videoUrl(); break;
        case 22: *reinterpret_cast< bool*>(_v) = isNSFW(); break;
        case 23: *reinterpret_cast< bool*>(_v) = isSaved(); break;
        case 24: *reinterpret_cast< bool*>(_v) = isLocked(); break;
        case 25: *reinterpret_cast< bool*>(_v) = isStickied(); break;
        case 26: *reinterpret_cast< bool*>(_v) = isArchived(); break;
        case 27: *reinterpret_cast< int*>(_v) = userVote(); break;
        case 28: *reinterpret_cast< bool*>(_v) = isGallery(); break;
        case 29: *reinterpret_cast< QStringList*>(_v) = galleryImages(); break;
        case 30: *reinterpret_cast< int*>(_v) = galleryCount(); break;
        }
        _id -= 31;
    } else if (_c == QMetaObject::WriteProperty) {
        _id -= 31;
    } else if (_c == QMetaObject::ResetProperty) {
        _id -= 31;
    } else if (_c == QMetaObject::QueryPropertyDesignable) {
        _id -= 31;
    } else if (_c == QMetaObject::QueryPropertyScriptable) {
        _id -= 31;
    } else if (_c == QMetaObject::QueryPropertyStored) {
        _id -= 31;
    } else if (_c == QMetaObject::QueryPropertyEditable) {
        _id -= 31;
    } else if (_c == QMetaObject::QueryPropertyUser) {
        _id -= 31;
    }
#endif // QT_NO_PROPERTIES
    return _id;
}

// SIGNAL 0
void Reddit::RedditPost::loaded()
{
    QMetaObject::activate(this, &staticMetaObject, 0, 0);
}
QT_END_MOC_NAMESPACE
