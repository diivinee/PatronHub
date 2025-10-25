# PatronHub - Decentralized Creator Support Network

## Vision

PatronHub reimagines creator patronage for the blockchain era. Unlike traditional platforms that take large cuts and control creator-supporter relationships, PatronHub puts power back in the hands of artists, writers, musicians, and developers through decentralized technology.

## The Problem We Solve

Traditional creator platforms suffer from:
- **High Fees**: 5-12% platform cuts plus payment processing
- **Centralized Control**: Arbitrary content policies and account suspensions
- **No Ownership**: Supporters don't truly own their relationship with creators
- **Limited Rewards**: Few incentives for long-term, consistent support

PatronHub eliminates these issues with blockchain transparency and crypto economics.

## How It Works

### For Supporters

1. **Pledge STX**: Support creators with any amount above the minimum threshold (1.5 STX default)
2. **Earn Loyalty Tokens**: Receive tokens equal to your pledge amount immediately
3. **Build Consistency**: Maintain monthly pledge streaks for recognition
4. **Unlock VIP Status**: Reach 25x minimum total pledges to claim a 15% bonus reward

### For Creators

Creators receive direct support without intermediaries. The smart contract holds funds which can be withdrawn by the hub owner (typically a creator DAO or trusted multisig).

### Creator Categories

Supporters can tag pledges with creator categories:
- `"visual-arts"` - Painters, illustrators, graphic designers
- `"music"` - Musicians, producers, sound designers
- `"writing"` - Authors, journalists, poets
- `"gaming"` - Game developers, streamers
- `"education"` - Teachers, tutorial creators
- `"open-source"` - Software developers, protocol builders

## Token Economics

### Loyalty Token Utility

Loyalty tokens represent verifiable support history and unlock:
- Access tiers on creator platforms
- Governance rights in creator DAOs
- NFT airdrops and exclusive content
- Trading on DEXes for liquidity

### VIP Rewards Program

Supporters who pledge 37.5 STX total (25x the 1.5 STX minimum) become VIPs:
- Earn 6.67% bonus loyalty tokens (calculated as total/15)
- One-time reward per supporter address
- Permanent VIP status badge

### Monthly Consistency Streaks

Pledge within 4,320 blocks (~30 days) of your last pledge to maintain your streak. Higher streaks signal dedicated supporters and may unlock future benefits.

## Technical Specifications

### Smart Contract Functions

**Public Functions**

```clarity
;; Pledge to creators
(pledge-to-creator amount category)

;; Claim VIP rewards (requires 25x minimum total)
(collect-vip-reward)

;; Admin: Update minimum pledge
(set-min-pledge new-minimum)

;; Admin: Emergency halt
(toggle-hub-status)

;; Admin: Withdraw to creators
(withdraw-pledges amount)
```

**Read-Only Functions**

```clarity
;; Get supporter profile
(get-supporter-info principal)

;; Get specific pledge details
(get-pledge-details pledge-id)

;; Platform-wide statistics
(hub-statistics)
```

### Data Structures

**supporter-profile**
```
{
  lifetime-pledges: total STX pledged
  support-count: number of pledges made
  last-pledge-block: most recent pledge block
  vip-collected: has claimed VIP bonus
  monthly-consistency: current streak count
}
```

**pledge-history**
```
{
  supporter: pledger's principal
  pledge-value: STX amount
  block-timestamp: when pledge occurred
  pass-id: unique pledge identifier
  creator-category: optional category tag
}
```

## Getting Started

### Prerequisites
- Stacks wallet (Hiro Wallet, Xverse, or Leather)
- STX tokens for pledges
- Basic understanding of Clarity contracts

### Making Your First Pledge

```bash
# Using Clarinet CLI
clarinet contracts call patron-hub pledge-to-creator u1500000 (some "open-source")

# Or via Stacks Explorer
# Navigate to contract -> pledge-to-creator
# Amount: 1500000 (1.5 STX)
# Category: "open-source"
```

### Checking Your Status

```bash
clarinet contracts call patron-hub get-supporter-info 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
```

## Use Cases

### Independent Artists
Receive direct support from fans without gallery or platform fees. Supporters earn tokens that unlock exclusive art drops.

### Open Source Developers
Sustain full-time development through decentralized patronage. Token holders vote on feature priorities.

### Content Creators
Build sustainable income from true fans who own their supporter status as blockchain assets.

### Educational Creators
Monetize courses and tutorials with transparent, verifiable supporter tracking.

## Error Codes

| Code | Error | Solution |
|------|-------|----------|
| u400 | Access denied | Only admin can perform this action |
| u401 | Pledge too small | Increase amount to meet minimum |
| u403 | Reward already collected | VIP bonus claimed once per address |
| u405 | Hub halted | Platform paused for maintenance |
| u407 | Balance too low | Need 25x minimum for VIP status |
| u409 | Supporter not found | Address has no pledge history |
| u410 | Zero amount | Must pledge more than 0 STX |

## Security Features

- **Immutable Ownership**: Hub owner set at deployment
- **Emergency Halt**: Admin can pause pledges during security incidents
- **Transparent Ledger**: All pledges publicly verifiable
- **No Rug Pull**: Funds withdrawable only by designated owner

## Roadmap

### Q4 2025
- ✅ Core pledge and loyalty system
- ✅ VIP rewards program
- 🔄 Creator DAO integration toolkit

### Q1 2026
- NFT supporter badges with dynamic metadata
- Multi-creator pledge splitting
- Integration with Stacks NFT marketplaces

### Q2 2026
- Mobile app with wallet connect
- Subscription automation (recurring pledges)
- Cross-chain bridge for Ethereum supporters

### Q3 2026
- Creator analytics dashboard
- Loyalty token staking
- Governance token distribution

## Integration Guide

### For DApp Developers

```typescript
import { openContractCall } from '@stacks/connect';
import { uintCV, someCV, stringAsciiCV } from '@stacks/transactions';

async function supportCreator(amount: number, category: string) {
  await openContractCall({
    contractAddress: 'SP...',
    contractName: 'patron-hub',
    functionName: 'pledge-to-creator',
    functionArgs: [
      uintCV(amount),
      someCV(stringAsciiCV(category))
    ],
    onFinish: (data) => {
      console.log('Pledge successful:', data);
    }
  });
}
```

### For Creator Platforms

Integrate PatronHub as your payment rail:
1. Deploy contract with your multisig as owner
2. Build UI for supporters to pledge
3. Display loyalty token balances for access control
4. Withdraw pledges on your schedule

## Testing

```bash
# Run full test suite
clarinet test

# Check test coverage
clarinet check

# Deploy to testnet
clarinet deploy --testnet
```

Test coverage includes:
- Pledge flow with various amounts and categories
- Consistency streak calculation edge cases
- VIP eligibility and single-claim enforcement
- Admin functions and access control
- Emergency halt functionality

## Contributing

We welcome contributions from the creator economy community!

**Areas needing help:**
- Frontend UI/UX design
- Mobile wallet integration
- Documentation improvements
- Test coverage expansion
- Creator onboarding tools

**Process:**
1. Fork repository
2. Create feature branch
3. Write tests for new features
4. Submit PR with clear description
5. Respond to review feedback

## Community

- **Discord**: discord.gg/patronhub
- **Twitter**: @PatronHubSTX
- **Telegram**: t.me/patronhub
- **Forum**: forum.patronhub.art

## FAQ

**Q: Can I pledge to multiple creators?**
A: Yes! Each pledge is tracked separately. Consider deploying separate contracts per creator or building a registry.

**Q: Are loyalty tokens transferable?**
A: Yes, they're standard fungible tokens and can be traded on DEXes.

**Q: What happens if the hub owner loses their keys?**
A: Funds are locked. We recommend using a multisig or DAO for production deployments.

**Q: Can I cancel a pledge?**
A: No, pledges are final once confirmed. This is similar to traditional patronage platforms.

**Q: How are taxes handled?**
A: Consult your tax advisor. Pledges may be tax-deductible in some jurisdictions if supporting registered nonprofits.
