/****************************************************************************
** Meta object code from reading C++ file 'RedditRepository.h'
**
** Created by: The Qt Meta Object Compiler version 63 (Qt 4.8.6)
**
** WARNING! All changes made in this file will be lost!
*****************************************************************************/

#include "reddit/Repository/RedditRepository.h"
#if !defined(Q_MOC_OUTPUT_REVISION)
#error "The header file 'RedditRepository.h' doesn't include <QObject>."
#elif Q_MOC_OUTPUT_REVISION != 63
#error "This file was generated using the moc from 4.8.6. It"
#error "cannot be used with the include files from this version of Qt."
#error "(The moc has changed too much.)"
#endif

QT_BEGIN_MOC_NAMESPACE
static const uint qt_meta_data_Reddit__RedditRepository[] = {

 // content:
       6,       // revision
       0,       // classname
       0,    0, // classinfo
      14,   14, // methods
       0,    0, // properties
       0,    0, // enums/sets
       0,    0, // constructors
       0,       // flags
       7,       // signalCount

 // signals: signature, parameters, type, tag, flags
      34,   26,   25,   25, 0x05,
      61,   26,   25,   25, 0x05,
      98,   93,   25,   25, 0x05,
     122,   26,   25,   25, 0x05,
     153,   26,   25,   25, 0x05,
     183,   25,   25,   25, 0x05,
     214,  208,   25,   25, 0x05,

 // slots: signature, parameters, type, tag, flags
     237,   26,   25,   25, 0x0a,
     281,   26,   25,   25, 0x0a,
     330,   93,   25,   25, 0x0a,
     371,   26,   25,   25, 0x0a,
     419,   26,   25,   25, 0x0a,
     465,   25,   25,   25, 0x0a,
     499,  208,   25,   25, 0x0a,

       0        // eod
};

static const char qt_meta_stringdata_Reddit__RedditRepository[] = {
    "Reddit::RedditRepository\0\0listing\0"
    "homeLoaded(RedditListing*)\0"
    "subredditLoaded(RedditListing*)\0post\0"
    "postLoaded(RedditPost*)\0"
    "commentsLoaded(RedditListing*)\0"
    "searchResults(RedditListing*)\0"
    "authenticationRequired()\0error\0"
    "errorOccurred(QString)\0"
    "onServiceHomeLoaded(Reddit::RedditListing*)\0"
    "onServiceSubredditLoaded(Reddit::RedditListing*)\0"
    "onServicePostLoaded(Reddit::RedditPost*)\0"
    "onServiceCommentsLoaded(Reddit::RedditListing*)\0"
    "onServiceSearchLoaded(Reddit::RedditListing*)\0"
    "onServiceAuthenticationRequired()\0"
    "onServiceError(QString)\0"
};

void Reddit::RedditRepository::qt_static_metacall(QObject *_o, QMetaObject::Call _c, int _id, void **_a)
{
    if (_c == QMetaObject::InvokeMetaMethod) {
        Q_ASSERT(staticMetaObject.cast(_o));
        RedditRepository *_t = static_cast<RedditRepository *>(_o);
        switch (_id) {
        case 0: _t->homeLoaded((*reinterpret_cast< RedditListing*(*)>(_a[1]))); break;
        case 1: _t->subredditLoaded((*reinterpret_cast< RedditListing*(*)>(_a[1]))); break;
        case 2: _t->postLoaded((*reinterpret_cast< RedditPost*(*)>(_a[1]))); break;
        case 3: _t->commentsLoaded((*reinterpret_cast< RedditListing*(*)>(_a[1]))); break;
        case 4: _t->searchResults((*reinterpret_cast< RedditListing*(*)>(_a[1]))); break;
        case 5: _t->authenticationRequired(); break;
        case 6: _t->errorOccurred((*reinterpret_cast< QString(*)>(_a[1]))); break;
        case 7: _t->onServiceHomeLoaded((*reinterpret_cast< Reddit::RedditListing*(*)>(_a[1]))); break;
        case 8: _t->onServiceSubredditLoaded((*reinterpret_cast< Reddit::RedditListing*(*)>(_a[1]))); break;
        case 9: _t->onServicePostLoaded((*reinterpret_cast< Reddit::RedditPost*(*)>(_a[1]))); break;
        case 10: _t->onServiceCommentsLoaded((*reinterpret_cast< Reddit::RedditListing*(*)>(_a[1]))); break;
        case 11: _t->onServiceSearchLoaded((*reinterpret_cast< Reddit::RedditListing*(*)>(_a[1]))); break;
        case 12: _t->onServiceAuthenticationRequired(); break;
        case 13: _t->onServiceError((*reinterpret_cast< QString(*)>(_a[1]))); break;
        default: ;
        }
    }
}

const QMetaObjectExtraData Reddit::RedditRepository::staticMetaObjectExtraData = {
    0,  qt_static_metacall 
};

const QMetaObject Reddit::RedditRepository::staticMetaObject = {
    { &QObject::staticMetaObject, qt_meta_stringdata_Reddit__RedditRepository,
      qt_meta_data_Reddit__RedditRepository, &staticMetaObjectExtraData }
};

#ifdef Q_NO_DATA_RELOCATION
const QMetaObject &Reddit::RedditRepository::getStaticMetaObject() { return staticMetaObject; }
#endif //Q_NO_DATA_RELOCATION

const QMetaObject *Reddit::RedditRepository::metaObject() const
{
    return QObject::d_ptr->metaObject ? QObject::d_ptr->metaObject : &staticMetaObject;
}

void *Reddit::RedditRepository::qt_metacast(const char *_clname)
{
    if (!_clname) return 0;
    if (!strcmp(_clname, qt_meta_stringdata_Reddit__RedditRepository))
        return static_cast<void*>(const_cast< RedditRepository*>(this));
    return QObject::qt_metacast(_clname);
}

int Reddit::RedditRepository::qt_metacall(QMetaObject::Call _c, int _id, void **_a)
{
    _id = QObject::qt_metacall(_c, _id, _a);
    if (_id < 0)
        return _id;
    if (_c == QMetaObject::InvokeMetaMethod) {
        if (_id < 14)
            qt_static_metacall(this, _c, _id, _a);
        _id -= 14;
    }
    return _id;
}

// SIGNAL 0
void Reddit::RedditRepository::homeLoaded(RedditListing * _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 0, _a);
}

// SIGNAL 1
void Reddit::RedditRepository::subredditLoaded(RedditListing * _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 1, _a);
}

// SIGNAL 2
void Reddit::RedditRepository::postLoaded(RedditPost * _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 2, _a);
}

// SIGNAL 3
void Reddit::RedditRepository::commentsLoaded(RedditListing * _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 3, _a);
}

// SIGNAL 4
void Reddit::RedditRepository::searchResults(RedditListing * _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 4, _a);
}

// SIGNAL 5
void Reddit::RedditRepository::authenticationRequired()
{
    QMetaObject::activate(this, &staticMetaObject, 5, 0);
}

// SIGNAL 6
void Reddit::RedditRepository::errorOccurred(QString _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 6, _a);
}
QT_END_MOC_NAMESPACE
