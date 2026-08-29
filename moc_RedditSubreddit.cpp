/****************************************************************************
** Meta object code from reading C++ file 'RedditSubreddit.h'
**
** Created by: The Qt Meta Object Compiler version 63 (Qt 4.8.6)
**
** WARNING! All changes made in this file will be lost!
*****************************************************************************/

#include "reddit/Models/RedditSubreddit.h"
#if !defined(Q_MOC_OUTPUT_REVISION)
#error "The header file 'RedditSubreddit.h' doesn't include <QObject>."
#elif Q_MOC_OUTPUT_REVISION != 63
#error "This file was generated using the moc from 4.8.6. It"
#error "cannot be used with the include files from this version of Qt."
#error "(The moc has changed too much.)"
#endif

QT_BEGIN_MOC_NAMESPACE
static const uint qt_meta_data_Reddit__RedditSubreddit[] = {

 // content:
       6,       // revision
       0,       // classname
       0,    0, // classinfo
       1,   14, // methods
       8,   19, // properties
       0,    0, // enums/sets
       0,    0, // constructors
       0,       // flags
       1,       // signalCount

 // signals: signature, parameters, type, tag, flags
      25,   24,   24,   24, 0x05,

 // properties: name, type, flags
      42,   34, 0x0a095401,
      45,   34, 0x0a095401,
      51,   34, 0x0a095401,
      63,   34, 0x0a095401,
      79,   75, 0x02095401,
     100,   95, 0x01095401,
     107,   34, 0x0a095401,
     122,   34, 0x0a095401,

       0        // eod
};

static const char qt_meta_stringdata_Reddit__RedditSubreddit[] = {
    "Reddit::RedditSubreddit\0\0loaded()\0"
    "QString\0id\0title\0displayName\0description\0"
    "int\0subscriberCount\0bool\0over18\0"
    "headerImageUrl\0iconUrl\0"
};

void Reddit::RedditSubreddit::qt_static_metacall(QObject *_o, QMetaObject::Call _c, int _id, void **_a)
{
    if (_c == QMetaObject::InvokeMetaMethod) {
        Q_ASSERT(staticMetaObject.cast(_o));
        RedditSubreddit *_t = static_cast<RedditSubreddit *>(_o);
        switch (_id) {
        case 0: _t->loaded(); break;
        default: ;
        }
    }
    Q_UNUSED(_a);
}

const QMetaObjectExtraData Reddit::RedditSubreddit::staticMetaObjectExtraData = {
    0,  qt_static_metacall 
};

const QMetaObject Reddit::RedditSubreddit::staticMetaObject = {
    { &QObject::staticMetaObject, qt_meta_stringdata_Reddit__RedditSubreddit,
      qt_meta_data_Reddit__RedditSubreddit, &staticMetaObjectExtraData }
};

#ifdef Q_NO_DATA_RELOCATION
const QMetaObject &Reddit::RedditSubreddit::getStaticMetaObject() { return staticMetaObject; }
#endif //Q_NO_DATA_RELOCATION

const QMetaObject *Reddit::RedditSubreddit::metaObject() const
{
    return QObject::d_ptr->metaObject ? QObject::d_ptr->metaObject : &staticMetaObject;
}

void *Reddit::RedditSubreddit::qt_metacast(const char *_clname)
{
    if (!_clname) return 0;
    if (!strcmp(_clname, qt_meta_stringdata_Reddit__RedditSubreddit))
        return static_cast<void*>(const_cast< RedditSubreddit*>(this));
    return QObject::qt_metacast(_clname);
}

int Reddit::RedditSubreddit::qt_metacall(QMetaObject::Call _c, int _id, void **_a)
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
        case 1: *reinterpret_cast< QString*>(_v) = title(); break;
        case 2: *reinterpret_cast< QString*>(_v) = displayName(); break;
        case 3: *reinterpret_cast< QString*>(_v) = description(); break;
        case 4: *reinterpret_cast< int*>(_v) = subscriberCount(); break;
        case 5: *reinterpret_cast< bool*>(_v) = over18(); break;
        case 6: *reinterpret_cast< QString*>(_v) = headerImageUrl(); break;
        case 7: *reinterpret_cast< QString*>(_v) = iconUrl(); break;
        }
        _id -= 8;
    } else if (_c == QMetaObject::WriteProperty) {
        _id -= 8;
    } else if (_c == QMetaObject::ResetProperty) {
        _id -= 8;
    } else if (_c == QMetaObject::QueryPropertyDesignable) {
        _id -= 8;
    } else if (_c == QMetaObject::QueryPropertyScriptable) {
        _id -= 8;
    } else if (_c == QMetaObject::QueryPropertyStored) {
        _id -= 8;
    } else if (_c == QMetaObject::QueryPropertyEditable) {
        _id -= 8;
    } else if (_c == QMetaObject::QueryPropertyUser) {
        _id -= 8;
    }
#endif // QT_NO_PROPERTIES
    return _id;
}

// SIGNAL 0
void Reddit::RedditSubreddit::loaded()
{
    QMetaObject::activate(this, &staticMetaObject, 0, 0);
}
QT_END_MOC_NAMESPACE
