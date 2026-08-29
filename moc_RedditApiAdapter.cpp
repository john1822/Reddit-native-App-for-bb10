/****************************************************************************
** Meta object code from reading C++ file 'RedditApiAdapter.h'
**
** Created by: The Qt Meta Object Compiler version 63 (Qt 4.8.6)
**
** WARNING! All changes made in this file will be lost!
*****************************************************************************/

#include "reddit/adapters/RedditApiAdapter.h"
#if !defined(Q_MOC_OUTPUT_REVISION)
#error "The header file 'RedditApiAdapter.h' doesn't include <QObject>."
#elif Q_MOC_OUTPUT_REVISION != 63
#error "This file was generated using the moc from 4.8.6. It"
#error "cannot be used with the include files from this version of Qt."
#error "(The moc has changed too much.)"
#endif

QT_BEGIN_MOC_NAMESPACE
static const uint qt_meta_data_Reddit__RedditApiAdapter[] = {

 // content:
       6,       // revision
       0,       // classname
       0,    0, // classinfo
       2,   14, // methods
       0,    0, // properties
       0,    0, // enums/sets
       0,    0, // constructors
       0,       // flags
       0,       // signalCount

 // slots: signature, parameters, type, tag, flags
      32,   26,   25,   25, 0x0a,
      92,   74,   25,   25, 0x0a,

       0        // eod
};

static const char qt_meta_stringdata_Reddit__RedditApiAdapter[] = {
    "Reddit::RedditApiAdapter\0\0reply\0"
    "onNetworkRequestCompleted(QNetworkReply*)\0"
    "error,errorString\0"
    "onNetworkRequestError(Reddit::NetworkError,QString)\0"
};

void Reddit::RedditApiAdapter::qt_static_metacall(QObject *_o, QMetaObject::Call _c, int _id, void **_a)
{
    if (_c == QMetaObject::InvokeMetaMethod) {
        Q_ASSERT(staticMetaObject.cast(_o));
        RedditApiAdapter *_t = static_cast<RedditApiAdapter *>(_o);
        switch (_id) {
        case 0: _t->onNetworkRequestCompleted((*reinterpret_cast< QNetworkReply*(*)>(_a[1]))); break;
        case 1: _t->onNetworkRequestError((*reinterpret_cast< const Reddit::NetworkError(*)>(_a[1])),(*reinterpret_cast< const QString(*)>(_a[2]))); break;
        default: ;
        }
    }
}

const QMetaObjectExtraData Reddit::RedditApiAdapter::staticMetaObjectExtraData = {
    0,  qt_static_metacall 
};

const QMetaObject Reddit::RedditApiAdapter::staticMetaObject = {
    { &IRedditApiAdapter::staticMetaObject, qt_meta_stringdata_Reddit__RedditApiAdapter,
      qt_meta_data_Reddit__RedditApiAdapter, &staticMetaObjectExtraData }
};

#ifdef Q_NO_DATA_RELOCATION
const QMetaObject &Reddit::RedditApiAdapter::getStaticMetaObject() { return staticMetaObject; }
#endif //Q_NO_DATA_RELOCATION

const QMetaObject *Reddit::RedditApiAdapter::metaObject() const
{
    return QObject::d_ptr->metaObject ? QObject::d_ptr->metaObject : &staticMetaObject;
}

void *Reddit::RedditApiAdapter::qt_metacast(const char *_clname)
{
    if (!_clname) return 0;
    if (!strcmp(_clname, qt_meta_stringdata_Reddit__RedditApiAdapter))
        return static_cast<void*>(const_cast< RedditApiAdapter*>(this));
    return IRedditApiAdapter::qt_metacast(_clname);
}

int Reddit::RedditApiAdapter::qt_metacall(QMetaObject::Call _c, int _id, void **_a)
{
    _id = IRedditApiAdapter::qt_metacall(_c, _id, _a);
    if (_id < 0)
        return _id;
    if (_c == QMetaObject::InvokeMetaMethod) {
        if (_id < 2)
            qt_static_metacall(this, _c, _id, _a);
        _id -= 2;
    }
    return _id;
}
QT_END_MOC_NAMESPACE
