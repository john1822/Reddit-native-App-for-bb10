/****************************************************************************
** Meta object code from reading C++ file 'HttpClient.h'
**
** Created by: The Qt Meta Object Compiler version 63 (Qt 4.8.6)
**
** WARNING! All changes made in this file will be lost!
*****************************************************************************/

#include "network/HttpClient.h"
#if !defined(Q_MOC_OUTPUT_REVISION)
#error "The header file 'HttpClient.h' doesn't include <QObject>."
#elif Q_MOC_OUTPUT_REVISION != 63
#error "This file was generated using the moc from 4.8.6. It"
#error "cannot be used with the include files from this version of Qt."
#error "(The moc has changed too much.)"
#endif

QT_BEGIN_MOC_NAMESPACE
static const uint qt_meta_data_Reddit__HttpClient[] = {

 // content:
       6,       // revision
       0,       // classname
       0,    0, // classinfo
      11,   14, // methods
       2,   69, // properties
       0,    0, // enums/sets
       0,    0, // constructors
       0,       // flags
       7,       // signalCount

 // signals: signature, parameters, type, tag, flags
      26,   20,   19,   19, 0x05,
      65,   59,   19,   19, 0x05,
      95,   87,   19,   19, 0x05,
     116,   19,   19,   19, 0x05,
     175,  134,   19,   19, 0x05,
     222,   59,   19,   19, 0x05,
     269,  247,   19,   19, 0x05,

 // slots: signature, parameters, type, tag, flags
     301,   19,   19,   19, 0x0a,
     319,   19,   19,   19, 0x0a,
     341,   19,   19,   19, 0x0a,
     371,   19,   19,   19, 0x0a,

 // properties: name, type, flags
      87,  400, 0x01495001,
     405,  400, 0x01495001,

 // properties: notify_signal_id
       2,
       3,

       0        // eod
};

static const char qt_meta_stringdata_Reddit__HttpClient[] = {
    "Reddit::HttpClient\0\0reply\0"
    "requestCompleted(QNetworkReply*)\0error\0"
    "requestError(QString)\0running\0"
    "runningChanged(bool)\0userAuthChanged()\0"
    "accessToken,refreshToken,expiresIn,scope\0"
    "userTokenAcquired(QString,QString,int,QString)\0"
    "userTokenFailed(QString)\0accessToken,expiresIn\0"
    "userTokenRefreshed(QString,int)\0"
    "onReplyFinished()\0onAuthReplyFinished()\0"
    "onUserTokenExchangeFinished()\0"
    "onUserTokenRefreshFinished()\0bool\0"
    "isUserAuthenticated\0"
};

void Reddit::HttpClient::qt_static_metacall(QObject *_o, QMetaObject::Call _c, int _id, void **_a)
{
    if (_c == QMetaObject::InvokeMetaMethod) {
        Q_ASSERT(staticMetaObject.cast(_o));
        HttpClient *_t = static_cast<HttpClient *>(_o);
        switch (_id) {
        case 0: _t->requestCompleted((*reinterpret_cast< QNetworkReply*(*)>(_a[1]))); break;
        case 1: _t->requestError((*reinterpret_cast< const QString(*)>(_a[1]))); break;
        case 2: _t->runningChanged((*reinterpret_cast< bool(*)>(_a[1]))); break;
        case 3: _t->userAuthChanged(); break;
        case 4: _t->userTokenAcquired((*reinterpret_cast< const QString(*)>(_a[1])),(*reinterpret_cast< const QString(*)>(_a[2])),(*reinterpret_cast< int(*)>(_a[3])),(*reinterpret_cast< const QString(*)>(_a[4]))); break;
        case 5: _t->userTokenFailed((*reinterpret_cast< const QString(*)>(_a[1]))); break;
        case 6: _t->userTokenRefreshed((*reinterpret_cast< const QString(*)>(_a[1])),(*reinterpret_cast< int(*)>(_a[2]))); break;
        case 7: _t->onReplyFinished(); break;
        case 8: _t->onAuthReplyFinished(); break;
        case 9: _t->onUserTokenExchangeFinished(); break;
        case 10: _t->onUserTokenRefreshFinished(); break;
        default: ;
        }
    }
}

const QMetaObjectExtraData Reddit::HttpClient::staticMetaObjectExtraData = {
    0,  qt_static_metacall 
};

const QMetaObject Reddit::HttpClient::staticMetaObject = {
    { &QObject::staticMetaObject, qt_meta_stringdata_Reddit__HttpClient,
      qt_meta_data_Reddit__HttpClient, &staticMetaObjectExtraData }
};

#ifdef Q_NO_DATA_RELOCATION
const QMetaObject &Reddit::HttpClient::getStaticMetaObject() { return staticMetaObject; }
#endif //Q_NO_DATA_RELOCATION

const QMetaObject *Reddit::HttpClient::metaObject() const
{
    return QObject::d_ptr->metaObject ? QObject::d_ptr->metaObject : &staticMetaObject;
}

void *Reddit::HttpClient::qt_metacast(const char *_clname)
{
    if (!_clname) return 0;
    if (!strcmp(_clname, qt_meta_stringdata_Reddit__HttpClient))
        return static_cast<void*>(const_cast< HttpClient*>(this));
    return QObject::qt_metacast(_clname);
}

int Reddit::HttpClient::qt_metacall(QMetaObject::Call _c, int _id, void **_a)
{
    _id = QObject::qt_metacall(_c, _id, _a);
    if (_id < 0)
        return _id;
    if (_c == QMetaObject::InvokeMetaMethod) {
        if (_id < 11)
            qt_static_metacall(this, _c, _id, _a);
        _id -= 11;
    }
#ifndef QT_NO_PROPERTIES
      else if (_c == QMetaObject::ReadProperty) {
        void *_v = _a[0];
        switch (_id) {
        case 0: *reinterpret_cast< bool*>(_v) = isRunning(); break;
        case 1: *reinterpret_cast< bool*>(_v) = isUserAuthenticated(); break;
        }
        _id -= 2;
    } else if (_c == QMetaObject::WriteProperty) {
        _id -= 2;
    } else if (_c == QMetaObject::ResetProperty) {
        _id -= 2;
    } else if (_c == QMetaObject::QueryPropertyDesignable) {
        _id -= 2;
    } else if (_c == QMetaObject::QueryPropertyScriptable) {
        _id -= 2;
    } else if (_c == QMetaObject::QueryPropertyStored) {
        _id -= 2;
    } else if (_c == QMetaObject::QueryPropertyEditable) {
        _id -= 2;
    } else if (_c == QMetaObject::QueryPropertyUser) {
        _id -= 2;
    }
#endif // QT_NO_PROPERTIES
    return _id;
}

// SIGNAL 0
void Reddit::HttpClient::requestCompleted(QNetworkReply * _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 0, _a);
}

// SIGNAL 1
void Reddit::HttpClient::requestError(const QString & _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 1, _a);
}

// SIGNAL 2
void Reddit::HttpClient::runningChanged(bool _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 2, _a);
}

// SIGNAL 3
void Reddit::HttpClient::userAuthChanged()
{
    QMetaObject::activate(this, &staticMetaObject, 3, 0);
}

// SIGNAL 4
void Reddit::HttpClient::userTokenAcquired(const QString & _t1, const QString & _t2, int _t3, const QString & _t4)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)), const_cast<void*>(reinterpret_cast<const void*>(&_t2)), const_cast<void*>(reinterpret_cast<const void*>(&_t3)), const_cast<void*>(reinterpret_cast<const void*>(&_t4)) };
    QMetaObject::activate(this, &staticMetaObject, 4, _a);
}

// SIGNAL 5
void Reddit::HttpClient::userTokenFailed(const QString & _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 5, _a);
}

// SIGNAL 6
void Reddit::HttpClient::userTokenRefreshed(const QString & _t1, int _t2)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)), const_cast<void*>(reinterpret_cast<const void*>(&_t2)) };
    QMetaObject::activate(this, &staticMetaObject, 6, _a);
}
QT_END_MOC_NAMESPACE
