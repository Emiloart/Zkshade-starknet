use core::pedersen::pedersen;

pub fn compute_commitment(recovery_key: felt252, randomizer: felt252) -> felt252 {
    pedersen(recovery_key, randomizer)
}
