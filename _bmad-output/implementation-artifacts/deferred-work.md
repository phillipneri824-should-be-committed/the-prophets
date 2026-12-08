# Deferred Work

- **Transactional checkpoint/transition arrival saves** — `scripts/actors/checkpoint.gd:13` and `scripts/autoload/transition_service.gd:44` publish a live checkpoint before checking the result of `SaveService.write_safe()`. The review confirmed this predates E1-S04-B. A failed disk write can therefore leave live recovery targeting a boundary absent from the committed slot; address as a focused save-boundary hardening slice.
