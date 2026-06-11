pub mod commitment;

#[starknet::interface]
pub trait IZKShadeRegistry<TContractState> {
    fn register_commitment(ref self: TContractState, recovery_id: felt252, commitment: felt252);
    fn verify_recovery(
        self: @TContractState, recovery_id: felt252, computed_commitment: felt252,
    ) -> bool;
}

#[starknet::contract]
pub mod ZKShadeIdentityRegistry {
    use starknet::storage::{Map, StorageMapReadAccess, StorageMapWriteAccess};

    #[storage]
    struct Storage {
        commitments: Map<felt252, felt252>,
    }

    #[abi(embed_v0)]
    pub impl ZKShadeRegistryImpl of super::IZKShadeRegistry<ContractState> {
        fn register_commitment(
            ref self: ContractState, recovery_id: felt252, commitment: felt252,
        ) {
            let existing_commitment = self.commitments.read(recovery_id);
            assert(existing_commitment == 0, 'already registered');
            assert(commitment != 0, 'empty commitment');

            self.commitments.write(recovery_id, commitment);
        }

        fn verify_recovery(
            self: @ContractState, recovery_id: felt252, computed_commitment: felt252,
        ) -> bool {
            let stored_commitment = self.commitments.read(recovery_id);
            assert(stored_commitment != 0, 'unregistered id');
            assert(stored_commitment == computed_commitment, 'invalid recovery');

            true
        }
    }
}
