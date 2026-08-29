/****************************************************************************
** Meta object code from reading C++ file 'RedditComment.h'
**
** Created by: The Qt Meta Object Compiler version 63 (Qt 4.8.6)
**
** WARNING! All changes made in this file will be lost!
*****************************************************************************/

#include "reddit/Models/RedditComment.h"
#if !defined(Q_MOC_OUTPUT_REVISION)
#error "The header file 'RedditComment.h' doesn't include <QObject>."
#elif Q_MOC_OUTPUT_REVISION != 63
#error "This file was generated using the moc from 4.8.6. It"
#error "cannot be used with the include files from this version of Qt."
#error "(The moc has changed too much.)"
#endif

QT_BEGIN_MOC_NAMESPACE
static const uint qt_meta_data_Reddit__RedditComment[] = {

 // content:
       6,       // revision
       0,       // classname
       0,    0, // classinfo
       2,   14, // methods
      13,   24, // properties
       0,    0, // enums/sets
       0,    0, // constructors
       0,       // flags
       2,       // signalCount

 // signals: signature, parameters, type, tag, flags
      23,   22,   22,   22, 0x05,
      42,   32,   22,   22, 0x05,

 // properties: name, type, flags
      73,   65, 0x0a095401,
      76,   65, 0x0a095401,
      81,   65, 0x0a095401,
      88,   65, 0x0a095401,
      97,   93, 0x02095401,
     103,   93, 0x02095401,
     109,   65, 0x0a095401,
     121,  116, 0x01095401,
     130,  116, 0x01095401,
     139,  116, 0x01095401,
     144,  116, 0x01095401,
     150,  116, 0x01495001,
     172,  162, 0x10095401,

 // properties: notify_signal_id
       0,
       0,
       0,
       0,
       0,
       0,
       0,
       0,
       0,
       0,
       0,
       1,
       0,

       0        // eod
};

static const char qt_meta_stringdata_Reddit__RedditComment[] = {
    "Reddit::RedditComment\0\0loaded()\0"
    "collapsed\0collapsedChanged(bool)\0"
    "QString\0id\0name\0author\0body\0int\0score\0"
    "depth\0parent\0bool\0isEdited\0isAuthor\0"
    "isOp\0isMod\0isCollapsed\0QDateTime\0"
    "createdAt\0"
};

void Reddit::RedditComment::qt_static_metacall(QObject *_o, QMetaObject::Call _c, int _id, void **_a)
{
    if (_c == QMetaObject::InvokeMetaMethod) {
        Q_ASSERT(staticMetaObject.cast(_o));
        RedditComment *_t = static_cast<RedditComment *>(_o);
        switch (_id) {
        case 0: _t->loaded(); break;
        case 1: _t->collapsedChanged((*reinterpret_cast< bool(*)>(_a[1]))); break;
        default: ;
        }
    }
}

const QMetaObjectExtraData Reddit::RedditComment::staticMetaObjectExtraData = {
    0,  qt_static_metacall 
};

const QMetaObject Reddit::RedditComment::staticMetaObject = {
    { &QObject::staticMetaObject, qt_meta_stringdata_Reddit__RedditComment,
      qt_meta_data_Reddit__RedditComment, &staticMetaObjectExtraData }
};

#ifdef Q_NO_DATA_RELOCATION
const QMetaObject &Reddit::RedditComment::getStaticMetaObject() { return staticMetaObject; }
#endif //Q_NO_DATA_RELOCATION

const QMetaObject *Reddit::RedditComment::metaObject() const
{
    return QObject::d_ptr->metaObject ? QObject::d_ptr->metaObject : &staticMetaObject;
}

void *Reddit::RedditComment::qt_metacast(const char *_clname)
{
    if (!_clname) return 0;
    if (!strcmp(_clname, qt_meta_stringdata_Reddit__RedditComment))
        return static_cast<void*>(const_cast< RedditComment*>(this));
    return QObject::qt_metacast(_clname);
}

int Reddit::RedditComment::qt_metacall(QMetaObject::Call _c, int _id, void **_a)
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
        case 0: *reinterpret_cast< QString*>(_v) = id(); break;
        case 1: *reinterpret_cast< QString*>(_v) = name(); break;
        case 2: *reinterpret_cast< QString*>(_v) = author(); break;
        case 3: *reinterpret_cast< QString*>(_v) = body(); break;
        case 4: *reinterpret_cast< int*>(_v) = score(); break;
        case 5: *reinterpret_cast< int*>(_v) = depth(); break;
        case 6: *reinterpret_cast< QString*>(_v) = parent(); break;
        case 7: *reinterpret_cast< bool*>(_v) = isEdited(); break;
        case 8: *reinterpret_cast< bool*>(_v) = isAuthor(); break;
        case 9: *reinterpret_cast< bool*>(_v) = isOp(); break;
        case 10: *reinterpret_cast< bool*>(_v) = isMod(); break;
        case 11: *reinterpret_cast< bool*>(_v) = isCollapsed(); break;
        case 12: *reinterpret_cast< QDateTime*>(_v) = createdAt(); break;
        }
        _id -= 13;
    } else if (_c == QMetaObject::WriteProperty) {
        _id -= 13;
    } else if (_c == QMetaObject::ResetProperty) {
        _id -= 13;
    } else if (_c == QMetaObject::QueryPropertyDesignable) {
        _id -= 13;
    } else if (_c == QMetaObject::QueryPropertyScriptable) {
        _id -= 13;
    } else if (_c == QMetaObject::QueryPropertyStored) {
        _id -= 13;
    } else if (_c == QMetaObject::QueryPropertyEditable) {
        _id -= 13;
    } else if (_c == QMetaObject::QueryPropertyUser) {
        _id -= 13;
    }
#endif // QT_NO_PROPERTIES
    return _id;
}

// SIGNAL 0
void Reddit::RedditComment::loaded()
{
    QMetaObject::activate(this, &staticMetaObject, 0, 0);
}

// SIGNAL 1
void Reddit::RedditComment::collapsedChanged(bool _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 1, _a);
}
QT_END_MOC_NAMESPACE
