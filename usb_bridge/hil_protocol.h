#ifndef HIL_PROTOCOL_H
#define HIL_PROTOCOL_H
#include <stdint.h>
#include <stddef.h>
#define HIL_SIZE 20u
#define HIL_VERSION 1u
#define HIL_ECHO 1u
#define HIL_PI 2u
#define HIL_RESET 3u
typedef struct { uint8_t type; uint16_t seq; int32_t x,y,z; } HilFrame;
typedef struct { uint8_t buf[HIL_SIZE]; size_t n; uint32_t invalid; } HilParser;
typedef struct { float integral; float kp,ki,dt,vin; uint16_t last; uint8_t have_last; HilFrame cached; } HilController;
uint16_t hil_crc(const uint8_t *b, size_t n);
void hil_encode(const HilFrame *f,uint8_t out[HIL_SIZE]);
int hil_decode(const uint8_t b[HIL_SIZE],HilFrame *f);
int hil_feed(HilParser *p,uint8_t byte,HilFrame *out);
void hil_controller_init(HilController *c,float dt);
int hil_reply(HilController *c,const HilFrame *req,HilFrame *resp);
#endif

