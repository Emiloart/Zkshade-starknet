use snforge_std::{ContractClassTrait, DeclareResultTrait, declare};
use starknet::ContractAddress;
use zkshade::commitment::compute_commitment;
use zkshade::{
    IZKShadeRegistryDispatcher, IZKShadeRegistryDispatcherTrait,
    IZKShadeRegistrySafeDispatcher, IZKShadeRegistrySafeDispatcherTrait,
};

fn deploy_registry() -> ContractAddress {
    let contract = declare("ZKShadeIdentityRegistry").unwrap().contract_class();
    let (contract_address, _) = contract.deploy(@array![]).unwrap();
    contract_address
}

#[test]
fn test_register_commitment_success() {
    let contract_address = deploy_registry();
    let dispatcher = IZKShadeRegistryDispatcher { contract_address };
    let commitment = compute_commitment(111, 222);

    dispatcher.register_commitment(1001, commitment);

    assert(dispatcher.verify_recovery(1001, commitment), 'verify failed');
}

#[test]
#[feature("safe_dispatcher")]
fn test_duplicate_registration_fails() {
    let contract_address = deploy_registry();
    let dispatcher = IZKShadeRegistryDispatcher { contract_address };
    let safe_dispatcher = IZKShadeRegistrySafeDispatcher { contract_address };
    let commitment = compute_commitment(111, 222);

    dispatcher.register_commitment(1001, commitment);

    match safe_dispatcher.register_commitment(1001, commitment) {
        Result::Ok(_) => panic!("duplicate registration succeeded"),
        Result::Err(panic_data) => {
            assert(*panic_data.at(0) == 'already registered', *panic_data.at(0));
        },
    };
}

#[test]
fn test_verify_recovery_success() {
    let contract_address = deploy_registry();
    let dispatcher = IZKShadeRegistryDispatcher { contract_address };
    let commitment = compute_commitment(111, 222);

    dispatcher.register_commitment(1001, commitment);

    assert(dispatcher.verify_recovery(1001, commitment), 'verify failed');
}

#[test]
#[feature("safe_dispatcher")]
fn test_verify_recovery_wrong_key_fails() {
    let contract_address = deploy_registry();
    let dispatcher = IZKShadeRegistryDispatcher { contract_address };
    let safe_dispatcher = IZKShadeRegistrySafeDispatcher { contract_address };
    let commitment = compute_commitment(111, 222);
    let wrong_commitment = compute_commitment(333, 222);

    dispatcher.register_commitment(1001, commitment);

    match safe_dispatcher.verify_recovery(1001, wrong_commitment) {
        Result::Ok(_) => panic!("wrong key verified"),
        Result::Err(panic_data) => {
            assert(*panic_data.at(0) == 'invalid recovery', *panic_data.at(0));
        },
    };
}

#[test]
#[feature("safe_dispatcher")]
fn test_verify_recovery_wrong_randomizer_fails() {
    let contract_address = deploy_registry();
    let dispatcher = IZKShadeRegistryDispatcher { contract_address };
    let safe_dispatcher = IZKShadeRegistrySafeDispatcher { contract_address };
    let commitment = compute_commitment(111, 222);
    let wrong_commitment = compute_commitment(111, 444);

    dispatcher.register_commitment(1001, commitment);

    match safe_dispatcher.verify_recovery(1001, wrong_commitment) {
        Result::Ok(_) => panic!("wrong randomizer verified"),
        Result::Err(panic_data) => {
            assert(*panic_data.at(0) == 'invalid recovery', *panic_data.at(0));
        },
    };
}

#[test]
#[feature("safe_dispatcher")]
fn test_verify_unregistered_id_fails() {
    let contract_address = deploy_registry();
    let safe_dispatcher = IZKShadeRegistrySafeDispatcher { contract_address };
    let commitment = compute_commitment(111, 222);

    match safe_dispatcher.verify_recovery(1001, commitment) {
        Result::Ok(_) => panic!("unregistered id verified"),
        Result::Err(panic_data) => {
            assert(*panic_data.at(0) == 'unregistered id', *panic_data.at(0));
        },
    };
}
