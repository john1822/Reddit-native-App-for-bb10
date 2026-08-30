/****************************************************************************
** Meta object code from reading C++ file 'IRedditApiAdapter.h'
**
** Created by: The Qt Meta Object Compiler version 63 (Qt 4.8.6)
**
** WARNING! All changes made in this file will be lost!
*****************************************************************************/

#include "reddit/adapters/IRedditApiAdapter.h"
#if !defined(Q_MOC_OUTPUT_REVISION)
#error "The header file 'IRedditApiAdapter.h' doesn't include <QObject>."
#elif Q_MOC_OUTPUT_REVISION != 63
#error "This file was generated using the moc from 4.8.6. It"
#error "cannot be used with the include files from this version of Qt."
#error "(The moc has changed too much.)"
#endif

QT_BEGIN_MOC_NAMESPACE
static const uint qt_meta_data_Reddit__IRedditApiAdapter[] = {

 // content:
       6,       // revision
       0,       // classname
       0,    0, // classinfo
      15,   14, // methods
       0,    0, // properties
       0,    0, // enums/sets
       0,    0, // constructors
       0,       // flags
      15,       // signalCount

 // signals: signature, parameters, type, tag, flags
      35,   27,   26,   26, 0x05,
      70,   27,   26,   26, 0x05,
     120,  110,   26,   26, 0x05,
     163,  154,   26,   26, 0x05,
     192,   27,   26,   26, 0x05,
     241,  236,   26,   26, 0x05,
     273,   27,   26,   26, 0x05,
     312,   27,   26,   26, 0x05,
     356,  349,   26,   26, 0x05,
     378,   27,   26,   26, 0x05,
     421,   27,   26,   26, 0x05,
     465,   27,   26,   26, 0x05,
     523,  508,   26,   26, 0x05,
     555,  549,   26,   26, 0x05,
     578,   26,   26,   26, 0x05,

       0        // eod
};

static const char qt_meta_stringdata_Reddit__IRedditApiAdapter[] = {
    "Reddit::IRedditApiAdapter\0\0listing\0"
    "homeLoaded(Reddit::RedditListing*)\0"
    "subredditLoaded(Reddit::RedditListing*)\0"
    "aboutData\0subredditAboutLoaded(QVariantMap)\0"
    "userData\0userAboutLoaded(QVariantMap)\0"
    "userSubmittedLoaded(Reddit::RedditListing*)\0"
    "post\0postLoaded(Reddit::RedditPost*)\0"
    "commentsLoaded(Reddit::RedditListing*)\0"
    "searchLoaded(Reddit::RedditListing*)\0"
    "meData\0meLoaded(QVariantMap)\0"
    "mySubredditsLoaded(Reddit::RedditListing*)\0"
    "notificationsLoaded(Reddit::RedditListing*)\0"
    "chatMessagesLoaded(Reddit::RedditListing*)\0"
    "success,status\0messageSent(bool,QString)\0"
    "error\0errorOccurred(QString)\0"
    "authenticationRequired()\0"
};

void Reddit::IRedditApiAdapter::qt_static_metacall(QObject *_o, QMetaObject::Call _c, int _id, void **_a)
{
    if (_c == QMetaObject::InvokeMetaMethod) {
        Q_ASSERT(staticMetaObject.cast(_o));
        IRedditApiAdapter *_t = static_cast<IRedditApiAdapter *>(_o);
        switch (_id) {
        case 0: _t->homeLoaded((*reinterpret_cast< Reddit::RedditListing*(*)>(_a[1]))); break;
        case 1: _t->subredditLoaded((*reinterpret_cast< Reddit::RedditListing*(*)>(_a[1]))); break;
        case 2: _t->subredditAboutLoaded((*reinterpret_cast< const QVariantMap(*)>(_a[1]))); break;
        case 3: _t->userAboutLoaded((*reinterpret_cast< const QVariantMap(*)>(_a[1]))); break;
        case 4: _t->userSubmittedLoaded((*reinterpret_cast< Reddit::RedditListing*(*)>(_a[1]))); break;
        case 5: _t->postLoaded((*reinterpret_cast< Reddit::RedditPost*(*)>(_a[1]))); break;
        case 6: _t->commentsLoaded((*reinterpret_cast< Reddit::RedditListing*(*)>(_a[1]))); break;
        case 7: _t->searchLoaded((*reinterpret_cast< Reddit::RedditListing*(*)>(_a[1]))); break;
        case 8: _t->meLoaded((*reinterpret_cast< const QVariantMap(*)>(_a[1]))); break;
        case 9: _t->mySubredditsLoaded((*reinterpret_cast< Reddit::RedditListing*(*)>(_a[1]))); break;
        case 10: _t->notificationsLoaded((*reinterpret_cast< Reddit::RedditListing*(*)>(_a[1]))); break;
        case 11: _t->chatMessagesLoaded((*reinterpret_cast< Reddit::RedditListing*(*)>(_a[1]))); break;
        case 12: _t->messageSent((*reinterpret_cast< bool(*)>(_a[1])),(*reinterpret_cast< const QString(*)>(_a[2]))); break;
        case 13: _t->errorOccurred((*reinterpret_cast< const QString(*)>(_a[1]))); break;
        case 14: _t->authenticationRequired(); break;
        default: ;
        }
    }
}

const QMetaObjectExtraData Reddit::IRedditApiAdapter::staticMetaObjectExtraData = {
    0,  qt_static_metacall 
};

const QMetaObject Reddit::IRedditApiAdapter::staticMetaObject = {
    { &QObject::staticMetaObject, qt_meta_stringdata_Reddit__IRedditApiAdapter,
      qt_meta_data_Reddit__IRedditApiAdapter, &staticMetaObjectExtraData }
};

#ifdef Q_NO_DATA_RELOCATION
const QMetaObject &Reddit::IRedditApiAdapter::getStaticMetaObject() { return staticMetaObject; }
#endif //Q_NO_DATA_RELOCATION

const QMetaObject *Reddit::IRedditApiAdapter::metaObject() const
{
    return QObject::d_ptr->metaObject ? QObject::d_ptr->metaObject : &staticMetaObject;
}

void *Reddit::IRedditApiAdapter::qt_metacast(const char *_clname)
{
    if (!_clname) return 0;
    if (!strcmp(_clname, qt_meta_stringdata_Reddit__IRedditApiAdapter))
        return static_cast<void*>(const_cast< IRedditApiAdapter*>(this));
    return QObject::qt_metacast(_clname);
}

int Reddit::IRedditApiAdapter::qt_metacall(QMetaObject::Call _c, int _id, void **_a)
{
    _id = QObject::qt_metacall(_c, _id, _a);
    if (_id < 0)
        return _id;
    if (_c == QMetaObject::InvokeMetaMethod) {
        if (_id < 15)
            qt_static_metacall(this, _c, _id, _a);
        _id -= 15;
    }
    return _id;
}

// SIGNAL 0
void Reddit::IRedditApiAdapter::homeLoaded(Reddit::RedditListing * _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 0, _a);
}

// SIGNAL 1
void Reddit::IRedditApiAdapter::subredditLoaded(Reddit::RedditListing * _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 1, _a);
}

// SIGNAL 2
void Reddit::IRedditApiAdapter::subredditAboutLoaded(const QVariantMap & _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 2, _a);
}

// SIGNAL 3
void Reddit::IRedditApiAdapter::userAboutLoaded(const QVariantMap & _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 3, _a);
}

// SIGNAL 4
void Reddit::IRedditApiAdapter::userSubmittedLoaded(Reddit::RedditListing * _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 4, _a);
}

// SIGNAL 5
void Reddit::IRedditApiAdapter::postLoaded(Reddit::RedditPost * _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 5, _a);
}

// SIGNAL 6
void Reddit::IRedditApiAdapter::commentsLoaded(Reddit::RedditListing * _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 6, _a);
}

// SIGNAL 7
void Reddit::IRedditApiAdapter::searchLoaded(Reddit::RedditListing * _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 7, _a);
}

// SIGNAL 8
void Reddit::IRedditApiAdapter::meLoaded(const QVariantMap & _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 8, _a);
}

// SIGNAL 9
void Reddit::IRedditApiAdapter::mySubredditsLoaded(Reddit::RedditListing * _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 9, _a);
}

// SIGNAL 10
void Reddit::IRedditApiAdapter::notificationsLoaded(Reddit::RedditListing * _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 10, _a);
}

// SIGNAL 11
void Reddit::IRedditApiAdapter::chatMessagesLoaded(Reddit::RedditListing * _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 11, _a);
}

// SIGNAL 12
void Reddit::IRedditApiAdapter::messageSent(bool _t1, const QString & _t2)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)), const_cast<void*>(reinterpret_cast<const void*>(&_t2)) };
    QMetaObject::activate(this, &staticMetaObject, 12, _a);
}

// SIGNAL 13
void Reddit::IRedditApiAdapter::errorOccurred(const QString & _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 13, _a);
}

// SIGNAL 14
void Reddit::IRedditApiAdapter::authenticationRequired()
{
    QMetaObject::activate(this, &staticMetaObject, 14, 0);
}
QT_END_MOC_NAMESPACE
