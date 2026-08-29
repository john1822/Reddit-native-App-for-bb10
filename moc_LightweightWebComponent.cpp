/****************************************************************************
** Meta object code from reading C++ file 'LightweightWebComponent.h'
**
** Created by: The Qt Meta Object Compiler version 63 (Qt 4.8.6)
**
** WARNING! All changes made in this file will be lost!
*****************************************************************************/

#include "ui/components/web/LightweightWebComponent.h"
#if !defined(Q_MOC_OUTPUT_REVISION)
#error "The header file 'LightweightWebComponent.h' doesn't include <QObject>."
#elif Q_MOC_OUTPUT_REVISION != 63
#error "This file was generated using the moc from 4.8.6. It"
#error "cannot be used with the include files from this version of Qt."
#error "(The moc has changed too much.)"
#endif

QT_BEGIN_MOC_NAMESPACE
static const uint qt_meta_data_Reddit__LightweightWebComponent[] = {

 // content:
       6,       // revision
       0,       // classname
       0,    0, // classinfo
       6,   14, // methods
       0,    0, // properties
       0,    0, // enums/sets
       0,    0, // constructors
       0,       // flags
       4,       // signalCount

 // signals: signature, parameters, type, tag, flags
      41,   33,   32,   32, 0x05,
      65,   58,   32,   32, 0x05,
      94,   90,   32,   32, 0x05,
     128,  122,   32,   32, 0x05,

 // slots: signature, parameters, type, tag, flags
     161,  151,   32,   32, 0x0a,
     182,   58,   32,   32, 0x0a,

       0        // eod
};

static const char qt_meta_stringdata_Reddit__LightweightWebComponent[] = {
    "Reddit::LightweightWebComponent\0\0"
    "success\0pageLoaded(bool)\0result\0"
    "scriptEvaluated(QString)\0url\0"
    "externalUrlRequest(QString)\0error\0"
    "errorOccurred(QString)\0succeeded\0"
    "onLoadFinished(bool)\0onScriptEvaluated(QString)\0"
};

void Reddit::LightweightWebComponent::qt_static_metacall(QObject *_o, QMetaObject::Call _c, int _id, void **_a)
{
    if (_c == QMetaObject::InvokeMetaMethod) {
        Q_ASSERT(staticMetaObject.cast(_o));
        LightweightWebComponent *_t = static_cast<LightweightWebComponent *>(_o);
        switch (_id) {
        case 0: _t->pageLoaded((*reinterpret_cast< bool(*)>(_a[1]))); break;
        case 1: _t->scriptEvaluated((*reinterpret_cast< const QString(*)>(_a[1]))); break;
        case 2: _t->externalUrlRequest((*reinterpret_cast< const QString(*)>(_a[1]))); break;
        case 3: _t->errorOccurred((*reinterpret_cast< const QString(*)>(_a[1]))); break;
        case 4: _t->onLoadFinished((*reinterpret_cast< bool(*)>(_a[1]))); break;
        case 5: _t->onScriptEvaluated((*reinterpret_cast< const QString(*)>(_a[1]))); break;
        default: ;
        }
    }
}

const QMetaObjectExtraData Reddit::LightweightWebComponent::staticMetaObjectExtraData = {
    0,  qt_static_metacall 
};

const QMetaObject Reddit::LightweightWebComponent::staticMetaObject = {
    { &QObject::staticMetaObject, qt_meta_stringdata_Reddit__LightweightWebComponent,
      qt_meta_data_Reddit__LightweightWebComponent, &staticMetaObjectExtraData }
};

#ifdef Q_NO_DATA_RELOCATION
const QMetaObject &Reddit::LightweightWebComponent::getStaticMetaObject() { return staticMetaObject; }
#endif //Q_NO_DATA_RELOCATION

const QMetaObject *Reddit::LightweightWebComponent::metaObject() const
{
    return QObject::d_ptr->metaObject ? QObject::d_ptr->metaObject : &staticMetaObject;
}

void *Reddit::LightweightWebComponent::qt_metacast(const char *_clname)
{
    if (!_clname) return 0;
    if (!strcmp(_clname, qt_meta_stringdata_Reddit__LightweightWebComponent))
        return static_cast<void*>(const_cast< LightweightWebComponent*>(this));
    return QObject::qt_metacast(_clname);
}

int Reddit::LightweightWebComponent::qt_metacall(QMetaObject::Call _c, int _id, void **_a)
{
    _id = QObject::qt_metacall(_c, _id, _a);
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
void Reddit::LightweightWebComponent::pageLoaded(bool _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 0, _a);
}

// SIGNAL 1
void Reddit::LightweightWebComponent::scriptEvaluated(const QString & _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 1, _a);
}

// SIGNAL 2
void Reddit::LightweightWebComponent::externalUrlRequest(const QString & _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 2, _a);
}

// SIGNAL 3
void Reddit::LightweightWebComponent::errorOccurred(const QString & _t1)
{
    void *_a[] = { 0, const_cast<void*>(reinterpret_cast<const void*>(&_t1)) };
    QMetaObject::activate(this, &staticMetaObject, 3, _a);
}
QT_END_MOC_NAMESPACE
