/// Module: loot_box_system::loot_box
/// 
/// A loot box system where players can purchase loot boxes using fungible tokens
/// and receive randomly generated in-game items (NFTs) with varying rarity levels.
/// 
/// The randomness is verifiable and tamper-proof using Sui's native on-chain randomness.
module loot_box::loot_box {
    // ===== Imports =====
    use sui::coin::{Self, Coin};
    use sui::balance::{Self, Balance};
    use sui::dynamic_field; // Add this line
    use sui::event;
    use sui::random::{Self, Random};

    // ===== Error Codes =====
    /// Error when payment amount is insufficient
    const EInsufficientPayment: u64 = 0;
    /// Error when caller is not the admin
    ///const ENotAdmin: u64 = 1;
    /// Error when rarity weights don't sum to 100
    const EInvalidWeights: u64 = 2;

    // ===== Constants =====
    /// Default price for a loot box (in token base units)
    const DEFAULT_LOOT_BOX_PRICE: u64 = 100;

    // Rarity tier constants
    const RARITY_COMMON: u8 = 0;
    const RARITY_RARE: u8 = 1;
    const RARITY_EPIC: u8 = 2;
    const RARITY_LEGENDARY: u8 = 3;

    // Default rarity weights (must sum to 100)
    const DEFAULT_COMMON_WEIGHT: u8 = 60;
    const DEFAULT_RARE_WEIGHT: u8 = 25;
    const DEFAULT_EPIC_WEIGHT: u8 = 12;
    const DEFAULT_LEGENDARY_WEIGHT: u8 = 3;

    // ===== Structs =====

    /// Shared object storing game configuration
    /// Contains rarity weights, loot box price, and treasury

    public struct GameConfig<phantom T> has key {
        id: UID,
        /// Weight for Common rarity (0-100)
        common_weight: u8,
        /// Weight for Rare rarity (0-100)
        rare_weight: u8,
        /// Weight for Epic rarity (0-100)
        epic_weight: u8,
        /// Weight for Legendary rarity (0-100)
        legendary_weight: u8,
        /// Price to purchase one loot box
        loot_box_price: u64,
        /// Treasury collecting payments Changed from Coin<T> to Balance<T>
        treasury: Balance<T>, 
    }

    /// Capability granting admin privileges
    /// Holder can update game configuration
    public struct AdminCap has key, store {
        id: UID,
    }

    /// Owned object representing an unopened loot box
    /// Must be opened to receive a GameItem
    public struct LootBox has key, store {
        id: UID,
    }

    /// NFT representing an in-game item
    /// Has rarity tier and power level determined by randomness
    public struct GameItem has key, store {
        id: UID,
        /// Name of the item
        name: std::string::String,
        /// Rarity tier (0=Common, 1=Rare, 2=Epic, 3=Legendary)
        rarity: u8,
        /// Power level within the rarity's range
        power: u8,
    }

    /// Key for tracking user pity counters via dynamic fields
    public struct PityKey has copy, drop, store {
        user: address
    }

    // ===== Events =====

    /// Emitted when a loot box is opened
    public struct LootBoxOpened has copy, drop {
        /// ID of the minted GameItem
        item_id: ID,
        /// Rarity tier of the item
        rarity: u8,
        /// Power level of the item
        power: u8,
        /// Address of the player who opened the box
        owner: address,
    }

    // ===== Public Functions =====

    /// Initialize the game with default configuration
    /// Creates a shared GameConfig and transfers AdminCap to the caller
    /// 
    /// # Type Parameters
    /// * `T` - The fungible token type used for payments
    /// 
    /// # Arguments
    /// * `ctx` - Transaction context
    
    #[allow(lint(self_transfer))]
    public fun init_game<T>(ctx: &mut TxContext) {
        // TODO: Implement game initialization
        // 1. Create GameConfig with default weights and price
        // 2. Create empty treasury Coin<T>
        // 3. Share the GameConfig object
        // 4. Create AdminCap and transfer to tx sender
        
        
        // 1. Create GameConfig with default weights and an empty balance
        let config = GameConfig<T> {
            id: object::new(ctx),
            common_weight: DEFAULT_COMMON_WEIGHT,
            rare_weight: DEFAULT_RARE_WEIGHT,
            epic_weight: DEFAULT_EPIC_WEIGHT,
            legendary_weight: DEFAULT_LEGENDARY_WEIGHT,
            loot_box_price: DEFAULT_LOOT_BOX_PRICE,
            treasury: balance::zero<T>(),
        };

        // 2. Share the GameConfig object so anyone can read it and pay into it
        transfer::share_object(config);

        // 3. Create AdminCap and transfer to the transaction sender
        let admin_cap = AdminCap {
            id: object::new(ctx),
        };
        
        transfer::public_transfer(admin_cap, tx_context::sender(ctx));
    }

    /// Purchase a loot box by paying the required token amount
    /// 
    /// # Type Parameters
    /// * `T` - The fungible token type used for payments
    /// 
    /// # Arguments
    /// * `config` - Shared GameConfig object
    /// * `payment` - Coin used for payment (must be >= loot_box_price)
    /// * `ctx` - Transaction context
    /// 
    /// # Returns
    /// * `LootBox` - An unopened loot box object
    public fun purchase_loot_box<T>(
        config: &mut GameConfig<T>,
        payment: Coin<T>,
        ctx: &mut TxContext
    ): LootBox {
        // 1. Verify payment amount is sufficient
        assert!(coin::value(&payment) >= config.loot_box_price, EInsufficientPayment);

        // 2. Convert the payment Coin into a Balance and add it to the treasury
        let payment_balance = coin::into_balance(payment);
        balance::join(&mut config.treasury, payment_balance);

        // 3. Create and return the new LootBox object
        LootBox {
            id: object::new(ctx),
        }
    }

    /// Open a loot box and receive a random GameItem
    /// 
    /// IMPORTANT: This function MUST be marked as `entry` (not `public`) 
    /// to securely use on-chain randomness. This prevents the random value
    /// from being inspected by other functions before commitment.
    /// 
    /// # Type Parameters
    /// * `T` - The fungible token type used for payments
    /// 
    /// # Arguments
    /// * `config` - Shared GameConfig to read rarity weights
    /// * `loot_box` - The loot box to open (will be destroyed)
    /// * `r` - The Random object from address 0x8
    /// * `ctx` - Transaction context

    entry fun open_loot_box<T>(
        config: &mut GameConfig<T>, // CRITICAL: Changed from & to &mut
        loot_box: LootBox,
        r: &Random,
        ctx: &mut TxContext
    ) {
        // TODO: Implement loot box opening with secure randomness
        // 
        // CRITICAL RANDOMNESS STEPS:
        // 1. Create a new RandomGenerator: let mut gen = random::new_generator(r, ctx);
        // 2. Generate random number 0-99: let roll = random::generate_u8_in_range(&mut gen, 0, 99);
        // 3. Determine rarity based on roll and weights
        // 4. Generate power level within rarity's range
        // 5. Create GameItem with determined stats
        // 6. Emit LootBoxOpened event
        // 7. Delete the loot box
        // 8. Transfer GameItem to sender
        //
        // WARNING: Never pass RandomGenerator as a function argument!

        let sender = tx_context::sender(ctx);
        let mut gen = random::new_generator(r, ctx);

        // 1. Check existing pity counter via dynamic fields
        let pity_key = PityKey { user: sender };
        let mut current_pity = 0u8;
        
        if (dynamic_field::exists_(&config.id, pity_key)) {
            current_pity = *dynamic_field::borrow(&config.id, pity_key);
        };

        // 2. Determine rarity (force Legendary if pity >= 30)
        let rarity = if (current_pity >= 30) {
            RARITY_LEGENDARY
        } else {
            let roll = random::generate_u8_in_range(&mut gen, 0, 99);
            determine_rarity(roll, config.common_weight, config.rare_weight, config.epic_weight)
        };

        // 3. Update the Pity Counter
        if (rarity == RARITY_LEGENDARY) {
            // Reset to 0 on Legendary pull
            if (dynamic_field::exists_(&config.id, pity_key)) {
                let counter = dynamic_field::borrow_mut(&mut config.id, pity_key);
                *counter = 0u8; // Explicitly typed as u8
            } else {
                dynamic_field::add(&mut config.id, pity_key, 0u8);
            };
        } else {
            // Increment on failure
            if (dynamic_field::exists_(&config.id, pity_key)) {
                let counter = dynamic_field::borrow_mut(&mut config.id, pity_key);
                *counter = *counter + 1u8; // Explicitly typed as u8
            } else {
                dynamic_field::add(&mut config.id, pity_key, 1u8);
            };
        };

        // 4. Generate power level
        let (min_power, max_power) = get_power_range(rarity);
        let power = random::generate_u8_in_range(&mut gen, min_power, max_power);

        // 5. Mint and emit
        let item = GameItem {
            id: object::new(ctx),
            name: generate_item_name(rarity),
            rarity,
            power,
        };

        event::emit(LootBoxOpened {
            item_id: object::id(&item),
            rarity,
            power,
            owner: sender,
        });

        // 6. Cleanup and Transfer
        let LootBox { id: box_id } = loot_box;
        object::delete(box_id);
        transfer::public_transfer(item, sender);
    }

    /// Get the stats of a GameItem
    /// 
    /// # Arguments
    /// * `item` - Reference to the GameItem
    /// 
    /// # Returns
    /// * `(String, u8, u8)` - Tuple of (name, rarity, power)

    public fun get_item_stats(item: &GameItem): (std::string::String, u8, u8) {
        // TODO: Return item's name, rarity tier, and power level
        // Simply extract and return the fields from the struct
        (item.name, item.rarity, item.power)
    }

    /// Transfer a GameItem to another address
    /// 
    /// # Arguments
    /// * `item` - The GameItem to transfer
    /// * `recipient` - Address to receive the item
    public fun transfer_item(item: GameItem, recipient: address) {
        // TODO: Transfer the item to the recipient
        // Use the standard library public_transfer since GameItem has the 'store' ability
        transfer::public_transfer(item, recipient);
    }

    /// Burn (destroy) an unwanted GameItem
    /// 
    /// # Arguments
    /// * `item` - The GameItem to destroy
    public fun burn_item(item: GameItem) {
        // TODO: Delete/destroy the GameItem
        // To destroy an object in Move, you must destructure it and explicitly delete its UID.
        // The other fields (name, rarity, power) are primitive types and will drop automatically.
        let GameItem { id, name: _, rarity: _, power: _ } = item;
        object::delete(id);
    }

    /// Update the rarity weights (admin only)
    /// 
    /// # Type Parameters
    /// * `T` - The fungible token type
    /// 
    /// # Arguments
    /// * `_admin` - AdminCap proving admin privileges
    /// * `config` - Mutable reference to GameConfig
    /// * `common` - New weight for Common rarity
    /// * `rare` - New weight for Rare rarity
    /// * `epic` - New weight for Epic rarity
    /// * `legendary` - New weight for Legendary rarity
    public fun update_rarity_weights<T>(
        _admin: &AdminCap,
        config: &mut GameConfig<T>,
        common: u8,
        rare: u8,
        epic: u8,
        legendary: u8
    ) {
        // TODO: Implement weight update
        // 1. Verify weights sum to 100
        // 2. Update config with new weights

        // 1. Calculate the sum. We cast to u16 to prevent overflow panics during the addition
        let sum = (common as u16) + (rare as u16) + (epic as u16) + (legendary as u16);
        
        // 2. Verify weights sum to exactly 100
        assert!(sum == 100, EInvalidWeights);

        // 3. Update the config state
        config.common_weight = common;
        config.rare_weight = rare;
        config.epic_weight = epic;
        config.legendary_weight = legendary;
    }

    // ===== Helper Functions =====

    /// Determine rarity tier based on random roll and weights
    /// 
    /// # Arguments
    /// * `roll` - Random number 0-99
    /// * `common_weight` - Weight for Common
    /// * `rare_weight` - Weight for Rare
    /// * `epic_weight` - Weight for Epic
    /// 
    /// # Returns
    /// * `u8` - Rarity tier constant  
      
    fun determine_rarity(roll: u8, common_weight: u8, rare_weight: u8, epic_weight: u8): u8 {
        // TODO: Implement rarity determination
        // If roll < common_weight -> RARITY_COMMON
        // Else if roll < common_weight + rare_weight -> RARITY_RARE
        // Else if roll < common_weight + rare_weight + epic_weight -> RARITY_EPIC
        // Else -> RARITY_LEGENDARY
        if (roll < common_weight) {
            RARITY_COMMON
        } else if (roll < common_weight + rare_weight) {
            RARITY_RARE
        } else if (roll < common_weight + rare_weight + epic_weight) {
            RARITY_EPIC
        } else {
            RARITY_LEGENDARY
        }
    }

    /// Generate item name based on rarity
    /// 
    /// # Arguments
    /// * `rarity` - The rarity tier
    /// 
    /// # Returns
    /// * `String` - Generated item name

    fun generate_item_name(rarity: u8): std::string::String {
        // TODO: Return appropriate name based on rarity
        // Common -> "Common Sword"
        // Rare -> "Rare Blade"
        // Epic -> "Epic Weapon"
        // Legendary -> "Legendary Artifact"
        if (rarity == RARITY_COMMON) {
            std::string::utf8(b"Common Sword")
        } else if (rarity == RARITY_RARE) {
            std::string::utf8(b"Rare Blade")
        } else if (rarity == RARITY_EPIC) {
            std::string::utf8(b"Epic Weapon")
        } else {
            std::string::utf8(b"Legendary Artifact")
        }
    }

    /// Calculate power range based on rarity
    /// 
    /// # Arguments
    /// * `rarity` - The rarity tier
    /// 
    /// # Returns
    /// * `(u8, u8)` - Tuple of (min_power, max_power)
    
    fun get_power_range(rarity: u8): (u8, u8) {
        // TODO: Return power range for the given rarity
        // Common: 1-10
        // Rare: 11-25
        // Epic: 26-40
        // Legendary: 41-50
        if (rarity == RARITY_COMMON) {
            (1, 10)
        } else if (rarity == RARITY_RARE) {
            (11, 25)
        } else if (rarity == RARITY_EPIC) {
            (26, 40)
        } else {
            (41, 50)
        }
    }

    // ===== Getter Functions =====

    /// Get the current loot box price
    public fun get_loot_box_price<T>(config: &GameConfig<T>): u64 {
        config.loot_box_price
    }

    /// Get all rarity weights
    public fun get_rarity_weights<T>(config: &GameConfig<T>): (u8, u8, u8, u8) {
        (config.common_weight, config.rare_weight, config.epic_weight, config.legendary_weight)
    }
}