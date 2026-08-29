/****************************************************************************
** Meta object code from reading C++ file 'PostPage.h'
**
** Created by: The Qt Meta Object Compiler version 63 (Qt 4.8.6)
**
** WARNING! All changes made in this file will be lost!
*****************************************************************************/

#include "ui/components/post/PostPage.h"
#if !defined(Q_MOC_OUTPUT_REVISION)
#error "The header file 'PostPage.h' doesn't include <QObject>."
#elif Q_MOC_OUTPUT_REVISION != 63
#error "This file was generated using the moc from 4.8.6. It"
#error "cannot be used with the include files from this version of Qt."
#error "(The moc has changed too much.)"
#endif

QT_BEGIN_MOC_NAMESPACE
static const uint qt_meta_data_Reddit__PostPage[] = {

 // content:
       6,       // revision
       0,       // classname
       0,    0, // classinfo
       6,   14, // methods
       0,    0, // properties
       0,    0, // enums/sets
       0,    0, // constructors
       0,       // flags
       1,       // signalCount

 // signals: signature, parameters, type, tag, flags
      18,   17,   17,   17, 0x05,

 // slots: signature, parameters, type, tag, flags
      36,   17,   17,   17, 0x0a,
      50,   45,   17,   17, 0x0a,
      99,   91,   17,   17, 0x0a,
     153,  147,   17,   17, 0x0a,
     177,   17,   17,   17, 0x0a,

       0        // eod
};

static const char qt_meta_stringdata_Reddit__PostPage[] = {
    "Reddit::PostPage\0\0goBackRequested()\0"
    "onBack()\0post\0onServicePostLoaded(Reddit::RedditPost*)\0"
    "listing\0onServiceCommentsLoaded(Reddit::RedditListing*)\0"
    "error\0onServiceError(QString)\0"
    "refreshComments()\0"
};

void Reddit::PostPage::qt_static_metacall(QObject *_o, QMetaObject::Call _c, int _id, void **_a)
{
    if (_c == QMetaObject::InvokeMetaMethod) {
        Q_ASSERT(staticMetaObject.cast(_o));
        PostPage *_t = static_cast<PostPage *>(_o);
        switch (_id) {
        case 0: _t->goBackRequested(); break;
        case 1: _t->onBack(); break;
        case 2: _t->onServicePostLoaded((*reinterpret_cast< Reddit::RedditPost*(*)>(_a[1]))); break;
        case 3: _t->onServiceCommentsLoaded((*reinterpret_cast< Reddit::RedditListing*(*)>(_a[1]))); break;
        case 4: _t->onServiceError((*reinterpret_cast< const QString(*)>(_a[1]))); break;
        case 5: _t->refreshComments(); break;
        default: ;
        }
    }
}

const QMetaObjectExtraData Reddit::PostPage::staticMetaObjectExtraData = {
    0,  qt_static_metacall 
};

const QMetaObject Reddit::PostPage::staticMetaObject = {
    { &bb::cascades::Page::staticMetaObject, qt_meta_stringdata_Reddit__PostPage,
      qt_meta_data_Reddit__PostPage, &staticMetaObjectExtraData }
};

#ifdef Q_NO_DATA_RELOCATION
const QMetaObject &Reddit::PostPage::getStaticMetaObject() { return staticMetaObject; }
#endif //Q_NO_DATA_RELOCATION

const QMetaObject *Reddit::PostPage::metaObject() const
{
    return QObject::d_ptr->metaObject ? QObject::d_ptr->metaObject : &staticMetaObject;
}

void *Reddit::PostPage::qt_metacast(const char *_clname)
{
    if (!_clname) return 0;
    if (!strcmp(_clname, qt_meta_stringdata_Reddit__PostPage))
        return static_cast<void*>(const_cast< PostPage*>(this));
    typedef bb::cascades::Page QMocSuperClass;
    return QMocSuperClass::qt_metacast(_clname);
}

int Reddit::PostPage::qt_metacall(QMetaObject::Call _c, int _id, void **_a)
{
    typedef bb::cascades::Page QMocSuperClass;
    _id = QMocSuperClass::qt_metacall(_c, _id, _a);
    if (_id < 0)
        return _id;
    if (_c == QMetaObject::InvokeMetaMethod) {
        if (_id < 6)
            qt_static_metacall(this, _c, _id, _a);
        _id -= 6;
    }
    return _id;
}

// SIGNAL 0
void Reddit::PostPage::goBackRequested()
{
    QMetaObject::activate(this, &staticMetaObject, 0, 0);
}
QT_END_MOC_NAMESPACE
