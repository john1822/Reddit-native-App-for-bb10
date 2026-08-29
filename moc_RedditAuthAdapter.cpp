/****************************************************************************
** Meta object code from reading C++ file 'RedditAuthAdapter.h'
**
** Created by: The Qt Meta Object Compiler version 63 (Qt 4.8.6)
**
** WARNING! All changes made in this file will be lost!
*****************************************************************************/

#include "reddit/auth/RedditAuthAdapter.h"
#if !defined(Q_MOC_OUTPUT_REVISION)
#error "The header file 'RedditAuthAdapter.h' doesn't include <QObject>."
#elif Q_MOC_OUTPUT_REVISION != 63
#error "This file was generated using the moc from 4.8.6. It"
#error "cannot be used with the include files from this version of Qt."
#error "(The moc has changed too much.)"
#endif

QT_BEGIN_MOC_NAMESPACE
static const uint qt_meta_data_Reddit__RedditAuthAdapter[] = {

 // content:
       6,       // revision
       0,       // classname
       0,    0, // classinfo
       5,   14, // methods
       0,    0, // properties
       0,    0, // enums/sets
       0,    0, // constructors
       0,       // flags
       5,       // signalCount

 // signals: signature, parameters, type, tag, flags
      35,   27,   26,   26, 0x05,
      85,   79,   26,   26, 0x05,
     115,   26,   26,   26, 0x05,
     132,   27,   26,   26, 0x05,
     167,   26,   26,   26, 0x05,

       0        // eod
};

static const char qt_meta_stringdata_Reddit__RedditAuthAdapter[] = {
    "Reddit::RedditAuthAdapter\0\0session\0"
    "authenticationSucceeded(RedditAuthSession*)\0"
    "error\0authenticationFailed(QString)\0"
    "sessionExpired()\0tokenRefreshed(RedditAuthSession*)\0"
    "loginRequired()\0"
};

void Reddit::RedditAuthAdapter::qt_static_metacall(QObject *_o, QMetaObject::Call _c, int _id, void **_a)
{
    if (_c == QMetaObject::InvokeMetaMethod) {
        Q_ASSERT(staticMetaObject.cast(_o));
        RedditAuthAdapter *_t = static_cast<RedditAuthAdapter *>(_o);
        switch (_id) {
        case 0: _t->authenticationSucceeded((*reinterpret_cast< RedditAuthSession*(*)>(_a[1]))); break;
        case 1: _t->authenticationFailed((*reinterpret_cast< QString(*)>(_a[1]))); break;
        case 2: _t->sessionExpired(); break;
        case 3: _t->tokenRefreshed((*reinterpret_cast< RedditAuthSession*(*)>(_a[1]))); break;
        case 4: _t->loginRequired(); break;
        default: ;
        }
    }
}

const QMetaObjectExtraData Reddit::RedditAuthAdapter::staticMetaObjectExtraData = {
    0,  qt_static_metacall 
};

const QMetaObject Reddit::RedditAuthAdapter::staticMetaObject = {
    { &QObject::staticMetaObject, qt_meta_stringdata_Reddit__RedditAuthAdapter,
      qt_meta_data_Reddit__RedditAuthAdapter, &staticMetaObjectExtraData }
};

#ifdef Q_NO_DATA_RELOCATION
const QMetaObject &Reddit::RedditAuthAdapter::getStaticMetaObject() { return staticMetaObject; }
#endif //Q_NO_DATA_RELOCATION

const QMetaObject *Reddit::RedditAuthAdapter::metaObject() const
{
    return QObject::d_ptr->metaObject ? QObject::d_ptr->metaObject : &staticMetaObject;
}

void *Reddit::RedditAuthAdapter::qt_metacast(const char *_clname)
{
    if (!_clname) return 0;
    if (!strcmp(_clname, qt_meta_stringdata_Reddit__RedditAuthAdapter))
        return static_cast<void*>(const_cast< RedditAuthAdapter*>(this));
    return QObject::qt_metacast(_clname);
}

int Reddit::RedditAuthAdapter::qt_metacall(QMetaObject::Call _c, int _id, void **_a)
{
    _id = QObject::qt_metacall(_c, _id, _a);
    if (_id < 0)
        return _id;
    if (_c == QMetaObject::InvokeMetaMethod) {
        if (_id < 5)
            qt_static_metacall(this, _c, _id, _a);
        _id -= 5;
    }
    return _id;
}

// SIGNAL 0
void Reddit::RedditAuthAdapter::authenticationSucceeded(RedditAuthSession * _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 0, _a);
}

// SIGNAL 1
void Reddit::RedditAuthAdapter::authenticationFailed(QString _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 1, _a);
}

// SIGNAL 2
void Reddit::RedditAuthAdapter::sessionExpired()
{
    QMetaObject::activate(this, &staticMetaObject, 2, 0);
}

// SIGNAL 3
void Reddit::RedditAuthAdapter::tokenRefreshed(RedditAuthSession * _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 3, _a);
}

// SIGNAL 4
void Reddit::RedditAuthAdapter::loginRequired()
{
    QMetaObject::activate(this, &staticMetaObject, 4, 0);
}
QT_END_MOC_NAMESPACE
