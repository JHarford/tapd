#ifndef CMultitouch_h
#define CMultitouch_h

#include <CoreFoundation/CoreFoundation.h>

// Opaque type for multitouch device
typedef struct __MTDevice *MTDeviceRef;

// Touch phases
typedef enum {
    MTTouchStateNotTracking = 0,
    MTTouchStateStartInRange = 1,
    MTTouchStateHoverInRange = 2,
    MTTouchStateMakeTouch = 3,
    MTTouchStateTouching = 4,
    MTTouchStateBreakTouch = 5,
    MTTouchStateLingerInRange = 6,
    MTTouchStateOutOfRange = 7
} MTTouchState;

// Touch data structure
typedef struct {
    int32_t frame;
    double timestamp;
    int32_t identifier;       // finger ID
    MTTouchState state;
    int32_t fingerID;
    int32_t handID;
    float normalized_x;       // 0.0 - 1.0 position
    float normalized_y;       // 0.0 - 1.0 position
    float total_x;            // absolute position
    float total_y;            // absolute position
    float velocity_x;
    float velocity_y;
    float angle;
    float major_axis;         // contact ellipse major axis
    float minor_axis;         // contact ellipse minor axis
    float absolute_x;
    float absolute_y;
    int32_t field14;
    int32_t field15;
    float size;               // contact size / pressure proxy
} MTTouch;

// Callback type
typedef void (*MTContactCallbackFunction)(MTDeviceRef device, MTTouch *data, int nFingers, double timestamp, int frame);

// Functions
CFArrayRef MTDeviceCreateList(void);
void MTRegisterContactFrameCallback(MTDeviceRef, MTContactCallbackFunction);
void MTDeviceStart(MTDeviceRef, int);
void MTDeviceStop(MTDeviceRef);
void MTUnregisterContactFrameCallback(MTDeviceRef, MTContactCallbackFunction);

#endif /* CMultitouch_h */
