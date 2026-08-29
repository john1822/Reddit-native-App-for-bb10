/****************************************************************************
** Meta object code from reading C++ file 'FeedListingComponent.h'
**
** Created by: The Qt Meta Object Compiler version 63 (Qt 4.8.6)
**
** WARNING! All changes made in this file will be lost!
*****************************************************************************/

#include "ui/components/feeds/FeedListingComponent.h"
#if !defined(Q_MOC_OUTPUT_REVISION)
#error "The header file 'FeedListingComponent.h' doesn't include <QObject>."
#elif Q_MOC_OUTPUT_REVISION != 63
#error "This file was generated using the moc from 4.8.6. It"
#error "cannot be used with the include files from this version of Qt."
#error "(The moc has changed too much.)"
#endif

QT_BEGIN_MOC_NAMESPACE
static const uint qt_meta_data_Reddit__FeedListingComponent[] = {

 // content:
       6,       // revision
       0,       // classname
       0,    0, // classinfo
       7,   14, // methods
       2,   49, // properties
       0,    0, // enums/sets
       0,    0, // constructors
       0,       // flags
       5,       // signalCount

 // signals: signature, parameters, type, tag, flags
      30,   29,   29,   29, 0x05,
      52,   47,   29,   29, 0x05,
      83,   75,   29,   29, 0x05,
     115,  109,   29,   29, 0x05,
     138,   29,   29,   29, 0x05,

 // slots: signature, parameters, type, tag, flags
     155,   29,   29,   29, 0x0a,
     165,   29,   29,   29, 0x0a,

 // properties: name, type, flags
     200,  176, 0x00095409,
     232,  209, 0x00495009,

 // properties: notify_signal_id
       0,
       0,

       0        // eod
};

static const char qt_meta_stringdata_Reddit__FeedListingComponent[] = {
    "Reddit::FeedListingComponent\0\0"
    "listingChanged()\0data\0itemSelected(QVariant)\0"
    "loading\0loadingStateChanged(bool)\0"
    "error\0errorOccurred(QString)\0"
    "retryRequested()\0refresh()\0loadMore()\0"
    "bb::cascades::ListView*\0listView\0"
    "Reddit::RedditListing*\0listing\0"
};

void Reddit::FeedListingComponent::qt_static_metacall(QObject *_o, QMetaObject::Call _c, int _id, void **_a)
{
    if (_c == QMetaObject::InvokeMetaMethod) {
        Q_ASSERT(staticMetaObject.cast(_o));
        FeedListingComponent *_t = static_cast<FeedListingComponent *>(_o);
        switch (_id) {
        case 0: _t->listingChanged(); break;
        case 1: _t->itemSelected((*reinterpret_cast< const QVariant(*)>(_a[1]))); break;
        case 2: _t->loadingStateChanged((*reinterpret_cast< bool(*)>(_a[1]))); break;
        case 3: _t->errorOccurred((*reinterpret_cast< const QString(*)>(_a[1]))); break;
        case 4: _t->retryRequested(); break;
        case 5: _t->refresh(); break;
        case 6: _t->loadMore(); break;
        default: ;
        }
    }
}

const QMetaObjectExtraData Reddit::FeedListingComponent::staticMetaObjectExtraData = {
    0,  qt_static_metacall 
};

const QMetaObject Reddit::FeedListingComponent::staticMetaObject = {
    { &QObject::staticMetaObject, qt_meta_stringdata_Reddit__FeedListingComponent,
      qt_meta_data_Reddit__FeedListingComponent, &staticMetaObjectExtraData }
};

#ifdef Q_NO_DATA_RELOCATION
const QMetaObject &Reddit::FeedListingComponent::getStaticMetaObject() { return staticMetaObject; }
#endif //Q_NO_DATA_RELOCATION

const QMetaObject *Reddit::FeedListingComponent::metaObject() const
{
    return QObject::d_ptr->metaObject ? QObject::d_ptr->metaObject : &staticMetaObject;
}

void *Reddit::FeedListingComponent::qt_metacast(const char *_clname)
{
    if (!_clname) return 0;
    if (!strcmp(_clname, qt_meta_stringdata_Reddit__FeedListingComponent))
        return static_cast<void*>(const_cast< FeedListingComponent*>(this));
    return QObject::qt_metacast(_clname);
}

int Reddit::FeedListingComponent::qt_metacall(QMetaObject::Call _c, int _id, void **_a)
{
    _id = QObject::qt_metacall(_c, _id, _a);
    if (_id < 0)
        return _id;
    if (_c == QMetaObject::InvokeMetaMethod) {
        if (_id < 7)
            qt_static_metacall(this, _c, _id, _a);
        _id -= 7;
    }
#ifndef QT_NO_PROPERTIES
      else if (_c == QMetaObject::ReadProperty) {
        void *_v = _a[0];
        switch (_id) {
        case 0: *reinterpret_cast< bb::cascades::ListView**>(_v) = listView(); break;
        case 1: *reinterpret_cast< Reddit::RedditListing**>(_v) = listing(); break;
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
void Reddit::FeedListingComponent::listingChanged()
{
    QMetaObject::activate(this, &staticMetaObject, 0, 0);
}

// SIGNAL 1
void Reddit::FeedListingComponent::itemSelected(const QVariant & _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 1, _a);
}

// SIGNAL 2
void Reddit::FeedListingComponent::loadingStateChanged(bool _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 2, _a);
}

// SIGNAL 3
void Reddit::FeedListingComponent::errorOccurred(const QString & _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 3, _a);
}

// SIGNAL 4
void Reddit::FeedListingComponent::retryRequested()
{
    QMetaObject::activate(this, &staticMetaObject, 4, 0);
}
QT_END_MOC_NAMESPACE
