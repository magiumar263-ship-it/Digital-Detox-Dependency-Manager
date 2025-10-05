# Digital Detox Dependency Manager

A sophisticated app ecosystem that helps you disconnect from technology through an intricate network of connected devices.

## Overview

The Digital Detox Dependency Manager is a comprehensive blockchain-based system designed to help users manage their digital wellness journey. This innovative platform combines the irony of using technology to disconnect from technology, creating a sophisticated ecosystem that tracks, monitors, and optimizes your digital detox experience.

## Architecture

The system consists of two main smart contracts:

### 1. Mindful Screen Time Maximizer (`mindful-screen-time-maximizer`)
- Tracks your digital wellness journey across 12 different apps
- Each app maintains its own notification system
- Provides comprehensive analytics on usage patterns
- Implements reward mechanisms for achieving digital wellness goals
- Manages user sessions and daily/weekly limits

### 2. Nature Experience Virtualizer (`nature-experience-virtualizer`)
- Provides authentic outdoor experiences through high-definition forest sounds
- Ensures users can experience nature while staying safely indoors
- Tracks virtual nature sessions and their impact on well-being
- Manages different nature environments and their associated benefits
- Integrates with the screen time maximizer for holistic wellness tracking

## Features

### Digital Wellness Tracking
- Multi-app integration with individual notification systems
- Real-time monitoring of screen time across different devices
- Personalized wellness goals and achievement tracking
- Community challenges and leaderboards

### Virtual Nature Experiences
- High-definition forest soundscapes
- Multiple nature environments (forest, ocean, mountain, etc.)
- Binaural audio for immersive experiences
- Session tracking and wellness impact measurement

### Smart Notifications
- Intelligent reminder system
- Customizable notification preferences
- Integration with daily routines and schedules
- Adaptive messaging based on user behavior

### Analytics & Insights
- Comprehensive usage reports
- Trend analysis and pattern recognition
- Wellness score calculation
- Personalized recommendations

## Technology Stack

- **Blockchain**: Stacks blockchain using Clarity smart contracts
- **Smart Contracts**: Two interconnected contracts managing different aspects of the system
- **Data Storage**: On-chain storage for critical user data and preferences
- **Testing Framework**: Clarinet testing environment

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Git

### Installation

1. Clone the repository:
```bash
git clone https://github.com/magiumar263-ship-it/Digital-Detox-Dependency-Manager.git
cd Digital-Detox-Dependency-Manager
```

2. Install dependencies:
```bash
npm install
```

3. Run tests:
```bash
clarinet test
```

4. Check contract syntax:
```bash
clarinet check
```

## Smart Contract Details

### Contract Functions

#### Mindful Screen Time Maximizer
- `register-user`: Register a new user in the system
- `log-session`: Record a new app usage session
- `set-daily-limit`: Configure daily screen time limits
- `get-usage-stats`: Retrieve user's usage statistics
- `claim-rewards`: Claim rewards for meeting wellness goals

#### Nature Experience Virtualizer
- `start-nature-session`: Begin a virtual nature experience
- `end-nature-session`: Complete a nature session with feedback
- `select-environment`: Choose from available nature environments
- `get-session-history`: Retrieve user's nature session history
- `update-preferences`: Customize nature experience preferences

### Data Types
- User profiles with wellness preferences
- Session records with timestamps and metadata
- Achievement tracking and reward systems
- Environment configurations and audio preferences

## Development

### Running Locally
```bash
clarinet console
```

### Testing
```bash
clarinet test
```

### Deployment
```bash
clarinet deploy --testnet
```

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Roadmap

- [ ] Integration with popular mobile apps
- [ ] AI-powered wellness recommendations
- [ ] Social features and community challenges
- [ ] Wearable device integration
- [ ] Advanced analytics dashboard
- [ ] Multi-language support

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

For support, email magiumar263@gmail.com or open an issue on GitHub.

## Acknowledgments

- Stacks blockchain community
- Clarity language developers
- Digital wellness research community
- Open-source audio library contributors

---

*Remember: The best way to disconnect from technology is to use more technology to manage your disconnection from technology.*