/****************************************************************************
** Meta object code from reading C++ file 'RedditUser.h'
**
** Created by: The Qt Meta Object Compiler version 63 (Qt 4.8.6)
**
** WARNING! All changes made in this file will be lost!
*****************************************************************************/

#include "reddit/Models/RedditUser.h"
#if !defined(Q_MOC_OUTPUT_REVISION)
#error "The header file 'RedditUser.h' doesn't include <QObject>."
#elif Q_MOC_OUTPUT_REVISION != 63
#error "This file was generated using the moc from 4.8.6. It"
#error "cannot be used with the include files from this version of Qt."
#error "(The moc has changed too much.)"
#endif

QT_BEGIN_MOC_NAMESPACE
static const uint qt_meta_data_Reddit__RedditUser[] = {

 // content:
       6,       // revision
       0,       // classname
       0,    0, // classinfo
       1,   14, // methods
      15,   19, // properties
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
      54,   29, 0x0a095401,
      70,   66, 0x02095401,
      76,   66, 0x02095401,
      86,   66, 0x02095401,
      99,   66, 0x02095401,
     120,  110, 0x10095401,
     130,   29, 0x0a095401,
     138,   29, 0x0a095401,
     153,  148, 0x01095401,
     160,  148, 0x01095401,
     166,  148, 0x01095401,
     177,   29, 0x0a095401,

       0        // eod
};

static const char qt_meta_stringdata_Reddit__RedditUser[] = {
    "Reddit::RedditUser\0\0loaded()\0QString\0"
    "id\0name\0username\0displayName\0int\0karma\0"
    "linkKarma\0commentKarma\0totalKarma\0"
    "QDateTime\0createdAt\0iconUrl\0bannerUrl\0"
    "bool\0isGold\0isMod\0isVerified\0bio\0"
};

void Reddit::RedditUser::qt_static_metacall(QObject *_o, QMetaObject::Call _c, int _id, void **_a)
{
    if (_c == QMetaObject::InvokeMetaMethod) {
        Q_ASSERT(staticMetaObject.cast(_o));
        RedditUser *_t = static_cast<RedditUser *>(_o);
        switch (_id) {
        case 0: _t->loaded(); break;
        default: ;
        }
    }
    Q_UNUSED(_a);
}

const QMetaObjectExtraData Reddit::RedditUser::staticMetaObjectExtraData = {
    0,  qt_static_metacall 
};

const QMetaObject Reddit::RedditUser::staticMetaObject = {
    { &QObject::staticMetaObject, qt_meta_stringdata_Reddit__RedditUser,
      qt_meta_data_Reddit__RedditUser, &staticMetaObjectExtraData }
};

#ifdef Q_NO_DATA_RELOCATION
const QMetaObject &Reddit::RedditUser::getStaticMetaObject() { return staticMetaObject; }
#endif //Q_NO_DATA_RELOCATION

const QMetaObject *Reddit::RedditUser::metaObject() const
{
    return QObject::d_ptr->metaObject ? QObject::d_ptr->metaObject : &staticMetaObject;
}

void *Reddit::RedditUser::qt_metacast(const char *_clname)
{
    if (!_clname) return 0;
    if (!strcmp(_clname, qt_meta_stringdata_Reddit__RedditUser))
        return static_cast<void*>(const_cast< RedditUser*>(this));
    return QObject::qt_metacast(_clname);
}

int Reddit::RedditUser::qt_metacall(QMetaObject::Call _c, int _id, void **_a)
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
        case 2: *reinterpret_cast< QString*>(_v) = username(); break;
        case 3: *reinterpret_cast< QString*>(_v) = displayName(); break;
        case 4: *reinterpret_cast< int*>(_v) = karma(); break;
        case 5: *reinterpret_cast< int*>(_v) = linkKarma(); break;
        case 6: *reinterpret_cast< int*>(_v) = commentKarma(); break;
        case 7: *reinterpret_cast< int*>(_v) = totalKarma(); break;
        case 8: *reinterpret_cast< QDateTime*>(_v) = createdAt(); break;
        case 9: *reinterpret_cast< QString*>(_v) = iconUrl(); break;
        case 10: *reinterpret_cast< QString*>(_v) = bannerUrl(); break;
        case 11: *reinterpret_cast< bool*>(_v) = isGold(); break;
        case 12: *reinterpret_cast< bool*>(_v) = isMod(); break;
        case 13: *reinterpret_cast< bool*>(_v) = isVerified(); break;
        case 14: *reinterpret_cast< QString*>(_v) = bio(); break;
        }
        _id -= 15;
    } else if (_c == QMetaObject::WriteProperty) {
        _id -= 15;
    } else if (_c == QMetaObject::ResetProperty) {
        _id -= 15;
    } else if (_c == QMetaObject::QueryPropertyDesignable) {
        _id -= 15;
    } else if (_c == QMetaObject::QueryPropertyScriptable) {
        _id -= 15;
    } else if (_c == QMetaObject::QueryPropertyStored) {
        _id -= 15;
    } else if (_c == QMetaObject::QueryPropertyEditable) {
        _id -= 15;
    } else if (_c == QMetaObject::QueryPropertyUser) {
        _id -= 15;
    }
#endif // QT_NO_PROPERTIES
    return _id;
}

// SIGNAL 0
void Reddit::RedditUser::loaded()
{
    QMetaObject::activate(this, &staticMetaObject, 0, 0);
}
QT_END_MOC_NAMESPACE
