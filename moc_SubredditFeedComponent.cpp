/****************************************************************************
** Meta object code from reading C++ file 'SubredditFeedComponent.h'
**
** Created by: The Qt Meta Object Compiler version 63 (Qt 4.8.6)
**
** WARNING! All changes made in this file will be lost!
*****************************************************************************/

#include "ui/components/feeds/SubredditFeedComponent.h"
#if !defined(Q_MOC_OUTPUT_REVISION)
#error "The header file 'SubredditFeedComponent.h' doesn't include <QObject>."
#elif Q_MOC_OUTPUT_REVISION != 63
#error "This file was generated using the moc from 4.8.6. It"
#error "cannot be used with the include files from this version of Qt."
#error "(The moc has changed too much.)"
#endif

QT_BEGIN_MOC_NAMESPACE
static const uint qt_meta_data_Reddit__SubredditFeedComponent[] = {

 // content:
       6,       // revision
       0,       // classname
       0,    0, // classinfo
       3,   14, // methods
       0,    0, // properties
       0,    0, // enums/sets
       0,    0, // constructors
       0,       // flags
       0,       // signalCount

 // slots: signature, parameters, type, tag, flags
      40,   32,   31,   31, 0x0a,
      95,   89,   31,   31, 0x0a,
     119,   31,   31,   31, 0x0a,

       0        // eod
};

static const char qt_meta_stringdata_Reddit__SubredditFeedComponent[] = {
    "Reddit::SubredditFeedComponent\0\0listing\0"
    "onServiceSubredditLoaded(Reddit::RedditListing*)\0"
    "error\0onServiceError(QString)\0"
    "refreshFeed()\0"
};

void Reddit::SubredditFeedComponent::qt_static_metacall(QObject *_o, QMetaObject::Call _c, int _id, void **_a)
{
    if (_c == QMetaObject::InvokeMetaMethod) {
        Q_ASSERT(staticMetaObject.cast(_o));
        SubredditFeedComponent *_t = static_cast<SubredditFeedComponent *>(_o);
        switch (_id) {
        case 0: _t->onServiceSubredditLoaded((*reinterpret_cast< Reddit::RedditListing*(*)>(_a[1]))); break;
        case 1: _t->onServiceError((*reinterpret_cast< const QString(*)>(_a[1]))); break;
        case 2: _t->refreshFeed(); break;
        default: ;
        }
    }
}

const QMetaObjectExtraData Reddit::SubredditFeedComponent::staticMetaObjectExtraData = {
    0,  qt_static_metacall 
};

const QMetaObject Reddit::SubredditFeedComponent::staticMetaObject = {
    { &bb::cascades::Page::staticMetaObject, qt_meta_stringdata_Reddit__SubredditFeedComponent,
      qt_meta_data_Reddit__SubredditFeedComponent, &staticMetaObjectExtraData }
};

#ifdef Q_NO_DATA_RELOCATION
const QMetaObject &Reddit::SubredditFeedComponent::getStaticMetaObject() { return staticMetaObject; }
#endif //Q_NO_DATA_RELOCATION

const QMetaObject *Reddit::SubredditFeedComponent::metaObject() const
{
    return QObject::d_ptr->metaObject ? QObject::d_ptr->metaObject : &staticMetaObject;
}

void *Reddit::SubredditFeedComponent::qt_metacast(const char *_clname)
{
    if (!_clname) return 0;
    if (!strcmp(_clname, qt_meta_stringdata_Reddit__SubredditFeedComponent))
        return static_cast<void*>(const_cast< SubredditFeedComponent*>(this));
    typedef bb::cascades::Page QMocSuperClass;
    return QMocSuperClass::qt_metacast(_clname);
}

int Reddit::SubredditFeedComponent::qt_metacall(QMetaObject::Call _c, int _id, void **_a)
{
    typedef bb::cascades::Page QMocSuperClass;
    _id = QMocSuperClass::qt_metacall(_c, _id, _a);
    if (_id < 0)
        return _id;
    if (_c == QMetaObject::InvokeMetaMethod) {
        if (_id < 3)
            qt_static_metacall(this, _c, _id, _a);
        _id -= 3;
    }
    return _id;
}
QT_END_MOC_NAMESPACE
