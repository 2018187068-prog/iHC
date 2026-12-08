#ifndef OHC_SCAN_FOREGROUND_ADMISSION_H
#define OHC_SCAN_FOREGROUND_ADMISSION_H
#include "ScanNativeRecoveryCandidate.h"
#include <stdbool.h>
#include <stdint.h>
#define OHC_ADMISSION_VERSION 1u
typedef struct {
 uint32_t version,size; uint64_t attempt; int64_t deadline;
 ohc_native_binding binding; uint8_t incarnation[16]; uint64_t nonce;
} ohc_admission_pin;
typedef struct { uint32_t version,size; uint64_t attempt; int64_t deadline;
 ohc_native_binding binding; uint8_t incarnation[16]; uint64_t nonce; uint32_t sequence,reserved;
} ohc_admission_frame;
typedef struct { ohc_admission_pin pin; bool consumed,revoked; } ohc_admission_receiver;
/* Pin must come from trusted provisioning before exec; descriptor metadata is not authority. */
bool ohc_admission_pin_valid(const ohc_admission_pin *,int64_t);
bool ohc_admission_send_active(int,const ohc_admission_pin *,const ohc_native_candidate *,const ohc_native_sample *,int64_t);
bool ohc_admission_receiver_init(ohc_admission_receiver *,const ohc_admission_pin *,int64_t);
/* One bounded frame; EOF, timeout, revoke, duplicates, and transaction mismatch deny. */
bool ohc_admission_receive(ohc_admission_receiver *,int,int64_t,bool);
#endif
