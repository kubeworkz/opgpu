# More realistic OpenVINO traces and memory policies (conceptual)

> Extends S3 with ResNet50/BERT/MLP/ViT-like sequences, reuse, and memory placement policies (host, resident weights, tiling, on-device pipeline).

## Best results per trace

| Trace | Horizon | Best route | Best memory policy | Coverage | Copies (ms) | E2E (ms) |
|---|---|---|---|---:|---:|---:|
| ResNet50_infer | near_term | D Precompiled blobs | full_on_device_pipeline | 0.6038 | 0.3817 | 5.1238 |
| ResNet50_infer | target | A Native plugin (target: mature) | full_on_device_pipeline | 0.7648 | 0.381 | 4.4876 |
| BERT_base_block | near_term | D Precompiled blobs | full_on_device_pipeline | 0.5667 | 0.5206 | 6.2556 |
| BERT_base_block | target | A Native plugin (target: mature) | full_on_device_pipeline | 0.7178 | 0.5179 | 5.7577 |
| MLP_recommender | near_term | D Precompiled blobs | full_on_device_pipeline | 0.6429 | 0.1141 | 1.6477 |
| MLP_recommender | target | A Native plugin (target: mature) | full_on_device_pipeline | 0.8143 | 0.1135 | 1.4207 |
| ViT_patch_head | near_term | D Precompiled blobs | full_on_device_pipeline | 0.5625 | 0.4666 | 5.2244 |
| ViT_patch_head | target | A Native plugin (target: mature) | full_on_device_pipeline | 0.7125 | 0.4666 | 4.8004 |

## Reading
- Policies with resident weights/tiling/on-device pipeline reduce H2D/D2H copies and E2E, especially on CNN/MLP; Transformer is still penalized by fallback in attention/softmax/norm.
- NV memory (PCM, M1/M3) favors `device_resident_weights` and reduces PCIe traffic; it requires coherence management and thermally limited updates.
- Calibrate with real IR graphs, tensor sizes, DMA layout, and the M0–M3/host memory map.
