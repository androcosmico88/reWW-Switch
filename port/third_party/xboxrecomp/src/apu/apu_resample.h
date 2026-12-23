/* SPDX-License-Identifier: LGPL-2.0-or-later
 * RE-SoT: persistent per-voice linear resampling. The VP pitch ratio is
 * output frames / source frames; ignoring it plays every source at 48 kHz.
 * This small pull-based implementation needs no libsamplerate dependency.
 * Source-end is distinct from a temporary streaming underrun, and the last
 * source frame occupies a full source interval before the voice completes. */
#pragma once
#include <math.h>
#include <stdbool.h>
#include <string.h>

#define RESOT_AUDIO_INPUT_FRAMES 64
typedef struct ResotAudioResampler {
    float input[RESOT_AUDIO_INPUT_FRAMES][2];
    unsigned count;
    unsigned head; /* RE-SoT: first valid frame; input[head .. head+count) */
    double phase;
    bool ended;
} ResotAudioResampler;

/* Return source frames read, or <=0 for no data. Set ended only for permanent
 * EOF, never for an empty stream segment that can be supplied later. */
typedef int (*ResotAudioRead)(void *context, float output[][2], int frames,
                             bool *ended);

static inline void resot_audio_resampler_reset(ResotAudioResampler *state)
{
    memset(state, 0, sizeof(*state));
}

static inline bool resot_audio_resampler_finished(const ResotAudioResampler *state)
{
    return state->ended && state->phase >= (double)state->count;
}

static inline int resot_audio_resample(ResotAudioResampler *state,
                                     float output[][2], int frames,
                                     double ratio, ResotAudioRead read,
                                     void *context)
{
    int produced = 0;
    bool stalled = false;
    double step;
    if (!(ratio > 0.0) || !isfinite(ratio)) return -1;
    step = 1.0 / ratio;
    if (!isfinite(step)) return -1;
    while (produced < frames) {
        /* reWW: while two source frames are there, the loop below does only this;
         * the same arithmetic in the same order, with the state in registers. */
        if (state->count >= 2) {
            const float (*in)[2] = (const float (*)[2])state->input + state->head;
            unsigned left = state->count;
            double phase = state->phase;
            while (produced < frames) {
                /* Without a branch on "a new source frame": it is a coin toss. Taking
                 * away a whole part of 0 changes nothing. */
                double whole = trunc(phase);
                if (phase >= 1.0 && phase >= (double)(left - 1)) break;   /* fewer than two left: below */
                unsigned skip = (unsigned)whole;
                left -= skip;
                in += skip;
                phase -= whole;
                {
                    float fraction = (float)phase;
                    float l = in[0][0], r = in[0][1];
                    output[produced][0] = l + fraction * (in[1][0] - l);
                    output[produced][1] = r + fraction * (in[1][1] - r);
                }
                ++produced;
                phase += step;
            }
            state->phase = phase;
            state->head += state->count - left;
            state->count = left;
            if (produced >= frames) break;
        }
        for (;;) {
            /* Keep the fraction across 32-sample VP blocks and pitch changes.
             * Consume skipped input in batches even for high pitch values. */
            if (state->phase >= 1.0 && state->count) {
                unsigned skip = state->phase >= state->count ? state->count
                                                           : (unsigned)state->phase;
                state->count -= skip;
                state->phase -= skip;
                /* RE-SoT: advance the read position; the frames move down only
                 * before the next read (was a memmove per output frame: 1.3
                 * million a 5 s, MEMSTAT run 184). */
                state->head = state->count ? state->head + skip : 0;
            }
            if (state->phase < 1.0 && state->count &&
                    (state->count >= 2 || state->ended || stalled)) break;
            if (state->ended || stalled)
                return produced ? produced : (state->ended ? 0 : -1);
            {
                /* Read only this output block's source demand plus one frame
                 * for interpolation, so guest cursors/stream notifications do
                 * not run arbitrarily far ahead of audible playback. */
                double demand = ceil(state->phase + (frames - produced - 1) * step) + 2;
                int room = RESOT_AUDIO_INPUT_FRAMES - (int)state->count;
                int wanted = demand >= RESOT_AUDIO_INPUT_FRAMES ? room
                           : (int)demand - (int)state->count;
                bool ended = false;
                int count;
                if (wanted > room) wanted = room;
                if (wanted < 1) wanted = 1;
                if (state->head) {
                    memmove(state->input, state->input + state->head,
                            state->count * sizeof(state->input[0]));
                    state->head = 0;
                }
                count = read(context, state->input + state->count, wanted, &ended);
                state->ended = ended;
                if (count > 0) state->count += (unsigned)count;
                else stalled = true;
            }
        }
        {
            unsigned next = state->count > 1 ? 1 : 0;
            float fraction = (float)state->phase;
            for (unsigned ch = 0; ch < 2; ++ch) {
                float first = state->input[state->head][ch];
                output[produced][ch] = first + fraction * (state->input[state->head + next][ch] - first);
            }
        }
        ++produced;
        state->phase += step;
    }
    return produced;
}
