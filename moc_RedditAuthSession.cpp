/****************************************************************************
** Meta object code from reading C++ file 'RedditAuthSession.h'
**
** Created by: The Qt Meta Object Compiler version 63 (Qt 4.8.6)
**
** WARNING! All changes made in this file will be lost!
*****************************************************************************/

#include "reddit/Models/RedditAuthSession.h"
#if !defined(Q_MOC_OUTPUT_REVISION)
#error "The header file 'RedditAuthSession.h' doesn't include <QObject>."
#elif Q_MOC_OUTPUT_REVISION != 63
#error "This file was generated using the moc from 4.8.6. It"
#error "cannot be used with the include files from this version of Qt."
#error "(The moc has changed too much.)"
#endif

QT_BEGIN_MOC_NAMESPACE
static const uint qt_meta_data_Reddit__RedditAuthSession[] = {

 // content:
       6,       // revision
       0,       // classname
       0,    0, // classinfo
       2,   14, // methods
       6,   24, // properties
       0,    0, // enums/sets
       0,    0, // constructors
       0,       // flags
       2,       // signalCount

 // signals: signature, parameters, type, tag, flags
      27,   26,   26,   26, 0x05,
      36,   26,   26,   26, 0x05,

 // properties: name, type, flags
      58,   50, 0x0a095401,
      70,   50, 0x0a095401,
      83,   50, 0x0a095401,
      97,   93, 0x02095401,
     107,   50, 0x0a095401,
     118,  113, 0x01095401,

       0        // eod
};

static const char qt_meta_stringdata_Reddit__RedditAuthSession[] = {
    "Reddit::RedditAuthSession\0\0loaded()\0"
    "invalidated()\0QString\0accessToken\0"
    "refreshToken\0tokenType\0int\0expiresIn\0"
    "scope\0bool\0isValid\0"
};

void Reddit::RedditAuthSession::qt_static_metacall(QObject *_o, QMetaObject::Call _c, int _id, void **_a)
{
    if (_c == QMetaObject::InvokeMetaMethod) {
        Q_ASSERT(staticMetaObject.cast(_o));
        RedditAuthSession *_t = static_cast<RedditAuthSession *>(_o);
        switch (_id) {
        case 0: _t->loaded(); break;
        case 1: _t->invalidated(); break;
        default: ;
        }
    }
    Q_UNUSED(_a);
}

const QMetaObjectExtraData Reddit::RedditAuthSession::staticMetaObjectExtraData = {
    0,  qt_static_metacall 
};

const QMetaObject Reddit::RedditAuthSession::staticMetaObject = {
    { &QObject::staticMetaObject, qt_meta_stringdata_Reddit__RedditAuthSession,
      qt_meta_data_Reddit__RedditAuthSession, &staticMetaObjectExtraData }
};

#ifdef Q_NO_DATA_RELOCATION
const QMetaObject &Reddit::RedditAuthSession::getStaticMetaObject() { return staticMetaObject; }
#endif //Q_NO_DATA_RELOCATION

const QMetaObject *Reddit::RedditAuthSession::metaObject() const
{
    return QObject::d_ptr->metaObject ? QObject::d_ptr->metaObject : &staticMetaObject;
}

void *Reddit::RedditAuthSession::qt_metacast(const char *_clname)
{
    if (!_clname) return 0;
    if (!strcmp(_clname, qt_meta_stringdata_Reddit__RedditAuthSession))
        return static_cast<void*>(const_cast< RedditAuthSession*>(this));
    return QObject::qt_metacast(_clname);
}

int Reddit::RedditAuthSession::qt_metacall(QMetaObject::Call _c, int _id, void **_a)
{
    _id = QObject::qt_metacall(_c, _id, _a);
    if (_id < 0)
        return _id;
    if (_c == QMetaObject::InvokeMetaMethod) {
        if (_id < 2)
            qt_static_metacall(this, _c, _id, _a);
        _id -= 2;
    }
#ifndef QT_NO_PROPERTIES
      else if (_c == QMetaObject::ReadProperty) {
        void *_v = _a[0];
        switch (_id) {
        case 0: *reinterpret_cast< QString*>(_v) = accessToken(); break;
        case 1: *reinterpret_cast< QString*>(_v) = refreshToken(); break;
        case 2: *reinterpret_cast< QString*>(_v) = tokenType(); break;
        case 3: *reinterpret_cast< int*>(_v) = expiresIn(); break;
        case 4: *reinterpret_cast< QString*>(_v) = scope(); break;
        case 5: *reinterpret_cast< bool*>(_v) = isValid(); break;
        }
        _id -= 6;
    } else if (_c == QMetaObject::WriteProperty) {
        _id -= 6;
    } else if (_c == QMetaObject::ResetProperty) {
        _id -= 6;
    } else if (_c == QMetaObject::QueryPropertyDesignable) {
        _id -= 6;
    } else if (_c == QMetaObject::QueryPropertyScriptable) {
        _id -= 6;
    } else if (_c == QMetaObject::QueryPropertyStored) {
        _id -= 6;
    } else if (_c == QMetaObject::QueryPropertyEditable) {
        _id -= 6;
    } else if (_c == QMetaObject::QueryPropertyUser) {
        _id -= 6;
    }
#endif // QT_NO_PROPERTIES
    return _id;
}

// SIGNAL 0
void Reddit::RedditAuthSession::loaded()
{
    QMetaObject::activate(this, &staticMetaObject, 0, 0);
}

// SIGNAL 1
void Reddit::RedditAuthSession::invalidated()
{
    QMetaObject::activate(this, &staticMetaObject, 1, 0);
}
QT_END_MOC_NAMESPACE
