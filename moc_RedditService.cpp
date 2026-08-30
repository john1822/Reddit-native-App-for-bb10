/****************************************************************************
** Meta object code from reading C++ file 'RedditService.h'
**
** Created by: The Qt Meta Object Compiler version 63 (Qt 4.8.6)
**
** WARNING! All changes made in this file will be lost!
*****************************************************************************/

#include "reddit/RedditService.h"
#if !defined(Q_MOC_OUTPUT_REVISION)
#error "The header file 'RedditService.h' doesn't include <QObject>."
#elif Q_MOC_OUTPUT_REVISION != 63
#error "This file was generated using the moc from 4.8.6. It"
#error "cannot be used with the include files from this version of Qt."
#error "(The moc has changed too much.)"
#endif

QT_BEGIN_MOC_NAMESPACE
static const uint qt_meta_data_Reddit__RedditService[] = {

 // content:
       6,       // revision
       0,       // classname
       0,    0, // classinfo
      24,   14, // methods
       2,  134, // properties
       0,    0, // enums/sets
       0,    0, // constructors
       0,       // flags
      14,       // signalCount

 // signals: signature, parameters, type, tag, flags
      31,   23,   22,   22, 0x05,
      66,   23,   22,   22, 0x05,
     116,  106,   22,   22, 0x05,
     159,  150,   22,   22, 0x05,
     188,   23,   22,   22, 0x05,
     237,  232,   22,   22, 0x05,
     269,   23,   22,   22, 0x05,
     308,   23,   22,   22, 0x05,
     346,   23,   22,   22, 0x05,
     383,   22,   22,   22, 0x05,
     408,   22,   22,   22, 0x05,
     432,  426,   22,   22, 0x05,
     462,  453,   22,   22, 0x05,
     492,  484,   22,   22, 0x05,

 // slots: signature, parameters, type, tag, flags
     507,   23,   22,   22, 0x08,
     544,   23,   22,   22, 0x08,
     586,  106,   22,   22, 0x08,
     622,  150,   22,   22, 0x08,
     653,   23,   22,   22, 0x08,
     699,  232,   22,   22, 0x08,
     733,   23,   22,   22, 0x08,
     774,   23,   22,   22, 0x08,
     813,  426,   22,   22, 0x08,
     838,   22,   22,   22, 0x08,

 // properties: name, type, flags
     884,  865, 0x00095409,
     901,  896, 0x01495001,

 // properties: notify_signal_id
       0,
      12,

       0        // eod
};

static const char qt_meta_stringdata_Reddit__RedditService[] = {
    "Reddit::RedditService\0\0listing\0"
    "homeLoaded(Reddit::RedditListing*)\0"
    "subredditLoaded(Reddit::RedditListing*)\0"
    "aboutData\0subredditAboutLoaded(QVariantMap)\0"
    "userData\0userAboutLoaded(QVariantMap)\0"
    "userSubmittedLoaded(Reddit::RedditListing*)\0"
    "post\0postLoaded(Reddit::RedditPost*)\0"
    "commentsLoaded(Reddit::RedditListing*)\0"
    "searchResults(Reddit::RedditListing*)\0"
    "searchLoaded(Reddit::RedditListing*)\0"
    "authenticationRequired()\0loginSuccessful()\0"
    "error\0loginFailed(QString)\0loggedIn\0"
    "loggedInChanged(bool)\0message\0"
    "error(QString)\0onHomeLoaded(Reddit::RedditListing*)\0"
    "onSubredditLoaded(Reddit::RedditListing*)\0"
    "onSubredditAboutLoaded(QVariantMap)\0"
    "onUserAboutLoaded(QVariantMap)\0"
    "onUserSubmittedLoaded(Reddit::RedditListing*)\0"
    "onPostLoaded(Reddit::RedditPost*)\0"
    "onCommentsLoaded(Reddit::RedditListing*)\0"
    "onSearchLoaded(Reddit::RedditListing*)\0"
    "onErrorOccurred(QString)\0"
    "onAuthenticationRequired()\0"
    "RedditAuthSession*\0authSession\0bool\0"
    "isLoggedIn\0"
};

void Reddit::RedditService::qt_static_metacall(QObject *_o, QMetaObject::Call _c, int _id, void **_a)
{
    if (_c == QMetaObject::InvokeMetaMethod) {
        Q_ASSERT(staticMetaObject.cast(_o));
        RedditService *_t = static_cast<RedditService *>(_o);
        switch (_id) {
        case 0: _t->homeLoaded((*reinterpret_cast< Reddit::RedditListing*(*)>(_a[1]))); break;
        case 1: _t->subredditLoaded((*reinterpret_cast< Reddit::RedditListing*(*)>(_a[1]))); break;
        case 2: _t->subredditAboutLoaded((*reinterpret_cast< const QVariantMap(*)>(_a[1]))); break;
        case 3: _t->userAboutLoaded((*reinterpret_cast< const QVariantMap(*)>(_a[1]))); break;
        case 4: _t->userSubmittedLoaded((*reinterpret_cast< Reddit::RedditListing*(*)>(_a[1]))); break;
        case 5: _t->postLoaded((*reinterpret_cast< Reddit::RedditPost*(*)>(_a[1]))); break;
        case 6: _t->commentsLoaded((*reinterpret_cast< Reddit::RedditListing*(*)>(_a[1]))); break;
        case 7: _t->searchResults((*reinterpret_cast< Reddit::RedditListing*(*)>(_a[1]))); break;
        case 8: _t->searchLoaded((*reinterpret_cast< Reddit::RedditListing*(*)>(_a[1]))); break;
        case 9: _t->authenticationRequired(); break;
        case 10: _t->loginSuccessful(); break;
        case 11: _t->loginFailed((*reinterpret_cast< QString(*)>(_a[1]))); break;
        case 12: _t->loggedInChanged((*reinterpret_cast< bool(*)>(_a[1]))); break;
        case 13: _t->error((*reinterpret_cast< QString(*)>(_a[1]))); break;
        case 14: _t->onHomeLoaded((*reinterpret_cast< Reddit::RedditListing*(*)>(_a[1]))); break;
        case 15: _t->onSubredditLoaded((*reinterpret_cast< Reddit::RedditListing*(*)>(_a[1]))); break;
        case 16: _t->onSubredditAboutLoaded((*reinterpret_cast< const QVariantMap(*)>(_a[1]))); break;
        case 17: _t->onUserAboutLoaded((*reinterpret_cast< const QVariantMap(*)>(_a[1]))); break;
        case 18: _t->onUserSubmittedLoaded((*reinterpret_cast< Reddit::RedditListing*(*)>(_a[1]))); break;
        case 19: _t->onPostLoaded((*reinterpret_cast< Reddit::RedditPost*(*)>(_a[1]))); break;
        case 20: _t->onCommentsLoaded((*reinterpret_cast< Reddit::RedditListing*(*)>(_a[1]))); break;
        case 21: _t->onSearchLoaded((*reinterpret_cast< Reddit::RedditListing*(*)>(_a[1]))); break;
        case 22: _t->onErrorOccurred((*reinterpret_cast< const QString(*)>(_a[1]))); break;
        case 23: _t->onAuthenticationRequired(); break;
        default: ;
        }
    }
}

const QMetaObjectExtraData Reddit::RedditService::staticMetaObjectExtraData = {
    0,  qt_static_metacall 
};

const QMetaObject Reddit::RedditService::staticMetaObject = {
    { &QObject::staticMetaObject, qt_meta_stringdata_Reddit__RedditService,
      qt_meta_data_Reddit__RedditService, &staticMetaObjectExtraData }
};

#ifdef Q_NO_DATA_RELOCATION
const QMetaObject &Reddit::RedditService::getStaticMetaObject() { return staticMetaObject; }
#endif //Q_NO_DATA_RELOCATION

const QMetaObject *Reddit::RedditService::metaObject() const
{
    return QObject::d_ptr->metaObject ? QObject::d_ptr->metaObject : &staticMetaObject;
}

void *Reddit::RedditService::qt_metacast(const char *_clname)
{
    if (!_clname) return 0;
    if (!strcmp(_clname, qt_meta_stringdata_Reddit__RedditService))
        return static_cast<void*>(const_cast< RedditService*>(this));
    return QObject::qt_metacast(_clname);
}

int Reddit::RedditService::qt_metacall(QMetaObject::Call _c, int _id, void **_a)
{
    _id = QObject::qt_metacall(_c, _id, _a);
    if (_id < 0)
        return _id;
    if (_c == QMetaObject::InvokeMetaMethod) {
        if (_id < 24)
            qt_static_metacall(this, _c, _id, _a);
        _id -= 24;
    }
#ifndef QT_NO_PROPERTIES
      else if (_c == QMetaObject::ReadProperty) {
        void *_v = _a[0];
        switch (_id) {
        case 0: *reinterpret_cast< RedditAuthSession**>(_v) = authSession(); break;
        case 1: *reinterpret_cast< bool*>(_v) = isLoggedIn(); break;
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
void Reddit::RedditService::homeLoaded(Reddit::RedditListing * _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 0, _a);
}

// SIGNAL 1
void Reddit::RedditService::subredditLoaded(Reddit::RedditListing * _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 1, _a);
}

// SIGNAL 2
void Reddit::RedditService::subredditAboutLoaded(const QVariantMap & _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 2, _a);
}

// SIGNAL 3
void Reddit::RedditService::userAboutLoaded(const QVariantMap & _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 3, _a);
}

// SIGNAL 4
void Reddit::RedditService::userSubmittedLoaded(Reddit::RedditListing * _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 4, _a);
}

// SIGNAL 5
void Reddit::RedditService::postLoaded(Reddit::RedditPost * _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 5, _a);
}

// SIGNAL 6
void Reddit::RedditService::commentsLoaded(Reddit::RedditListing * _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 6, _a);
}

// SIGNAL 7
void Reddit::RedditService::searchResults(Reddit::RedditListing * _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 7, _a);
}

// SIGNAL 8
void Reddit::RedditService::searchLoaded(Reddit::RedditListing * _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 8, _a);
}

// SIGNAL 9
void Reddit::RedditService::authenticationRequired()
{
    QMetaObject::activate(this, &staticMetaObject, 9, 0);
}

// SIGNAL 10
void Reddit::RedditService::loginSuccessful()
{
    QMetaObject::activate(this, &staticMetaObject, 10, 0);
}

// SIGNAL 11
void Reddit::RedditService::loginFailed(QString _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 11, _a);
}

// SIGNAL 12
void Reddit::RedditService::loggedInChanged(bool _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 12, _a);
}

// SIGNAL 13
void Reddit::RedditService::error(QString _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 13, _a);
}
QT_END_MOC_NAMESPACE
