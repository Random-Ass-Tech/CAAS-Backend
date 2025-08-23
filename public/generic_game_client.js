// Generic Game Client for Multiple Game Types

class GenericGameClient {
  constructor(gameType, companyId, gameId) {
    this.gameType = gameType;
    this.companyId = companyId;
    this.gameId = gameId;
    this.subscription = null;
    this.isRunning = false;
    this.eventHandlers = {};
    
    // Game-specific state
    this.gameState = {
      status: 'pending',
      currentMultiplier: 1.00,
      startTime: null,
      gameData: {}
    };
  }

  // Connect to the game channel
  connect() {
    if (this.subscription) {
      this.subscription.unsubscribe();
    }

    // Create ActionCable consumer
    const consumer = ActionCable.createConsumer();
    
    // Subscribe to the game channel
    this.subscription = consumer.subscriptions.create(
      { 
        channel: "GameChannel", 
        game_type: this.gameType,
        company_id: this.companyId,
        game_id: this.gameId
      },
      {
        connected: () => {
          console.log(`Connected to ${this.gameType} game channel`);
          this.trigger('connected');
        },

        disconnected: () => {
          console.log(`Disconnected from ${this.gameType} game channel`);
          this.trigger('disconnected');
        },

        received: (data) => {
          this.handleGameUpdate(data);
        }
      }
    );
  }

  // Handle real-time game updates
  handleGameUpdate(data) {
    console.log(`Received ${data.type} for ${this.gameType} game:`, data);
    
    switch (data.type) {
      case 'game_status':
        this.onGameStatus(data);
        break;
        
      case 'game_start':
        this.onGameStart(data);
        break;
        
      case 'status_update':
        this.onStatusUpdate(data);
        break;
        
      case 'realtime_update':
        this.onRealtimeUpdate(data);
        break;
        
      case 'game_end':
        this.onGameEnd(data);
        break;
        
      case 'error':
        this.onError(data);
        break;
        
      default:
        console.warn(`Unknown message type: ${data.type}`);
    }
  }

  // Game status received
  onGameStatus(data) {
    this.gameState.status = data.status;
    this.gameState.startTime = data.start_time;
    this.gameState.gameData = data;
    
    this.trigger('gameStatus', data);
    
    if (data.status === 'active') {
      this.isRunning = true;
      this.startGameSpecificLogic();
    }
  }

  // Game started
  onGameStart(data) {
    this.isRunning = true;
    this.gameState.startTime = data.start_time;
    
    this.trigger('gameStart', data);
    this.startGameSpecificLogic();
  }

  // Status update
  onStatusUpdate(data) {
    this.gameState.status = data.status;
    this.trigger('statusUpdate', data);
  }

  // Real-time update (game-specific)
  onRealtimeUpdate(data) {
    this.trigger('realtimeUpdate', data);
    
    // Handle game-specific real-time updates
    switch (this.gameType) {
      case 'crash':
        this.handleCrashUpdate(data);
        break;
      case 'dice':
        this.handleDiceUpdate(data);
        break;
      case 'roulette':
        this.handleRouletteUpdate(data);
        break;
    }
  }

  // Game ended
  onGameEnd(data) {
    this.isRunning = false;
    this.gameState.gameData = data;
    
    this.trigger('gameEnd', data);
    this.handleGameEnd(data);
  }

  // Error received
  onError(data) {
    this.trigger('error', data);
    console.error(`Game error: ${data.message}`);
  }

  // Game-specific logic
  startGameSpecificLogic() {
    switch (this.gameType) {
      case 'crash':
        this.startCrashAnimation();
        break;
      case 'dice':
        this.startDiceAnimation();
        break;
      case 'roulette':
        this.startRouletteAnimation();
        break;
    }
  }

  // Crash game specific handlers
  handleCrashUpdate(data) {
    if (data.current_multiplier) {
      this.gameState.currentMultiplier = data.current_multiplier;
      this.updateMultiplierDisplay(data.current_multiplier);
    }
  }

  startCrashAnimation() {
    // Start local multiplier animation for smooth display
    this.crashAnimationInterval = setInterval(() => {
      if (this.isRunning && this.gameState.startTime) {
        const elapsed = (Date.now() - new Date(this.gameState.startTime).getTime()) / 1000;
        const growthRate = 0.07;
        const multiplier = Math.exp(growthRate * elapsed);
        this.updateMultiplierDisplay(multiplier);
      }
    }, 50);
  }

  handleGameEnd(data) {
    // Stop any running animations
    if (this.crashAnimationInterval) {
      clearInterval(this.crashAnimationInterval);
    }
    
    // Handle game-specific end logic
    switch (this.gameType) {
      case 'crash':
        this.showCrashResult(data);
        break;
      case 'dice':
        this.showDiceResult(data);
        break;
      case 'roulette':
        this.showRouletteResult(data);
        break;
    }
  }

  // Display methods
  updateMultiplierDisplay(multiplier) {
    const element = document.getElementById('multiplier');
    if (element) {
      element.textContent = multiplier.toFixed(2) + 'x';
      
      if (multiplier >= 2.0) {
        element.classList.add('high-multiplier');
      } else {
        element.classList.remove('high-multiplier');
      }
    }
  }

  showCrashResult(data) {
    const element = document.getElementById('game-result');
    if (element) {
      element.innerHTML = `
        <h3>Game Crashed at ${data.crash_multiplier}x</h3>
        <p>Server Seed: ${data.server_seed}</p>
        <p>Previous Seed: ${data.prev_server_seed}</p>
        <p>Seed Hash: ${data.seed_hash}</p>
        <button onclick="verifyGame('${data.server_seed}', '${data.prev_server_seed}', '${data.seed_hash}')">
          Verify Fairness
        </button>
      `;
    }
  }

  showDiceResult(data) {
    const element = document.getElementById('game-result');
    if (element) {
      element.innerHTML = `
        <h3>Dice Result: ${data.dice_result}</h3>
        <p>Server Seed: ${data.server_seed}</p>
        <p>Previous Seed: ${data.prev_server_seed}</p>
        <p>Seed Hash: ${data.seed_hash}</p>
        <button onclick="verifyGame('${data.server_seed}', '${data.prev_server_seed}', '${data.seed_hash}')">
          Verify Fairness
        </button>
      `;
    }
  }

  showRouletteResult(data) {
    const element = document.getElementById('game-result');
    if (element) {
      element.innerHTML = `
        <h3>Roulette Result: ${data.roulette_number}</h3>
        <p>Server Seed: ${data.server_seed}</p>
        <p>Previous Seed: ${data.prev_server_seed}</p>
        <p>Seed Hash: ${data.seed_hash}</p>
        <button onclick="verifyGame('${data.server_seed}', '${data.prev_server_seed}', '${data.seed_hash}')">
          Verify Fairness
        </button>
      `;
    }
  }

  // Event handling system
  on(event, handler) {
    if (!this.eventHandlers[event]) {
      this.eventHandlers[event] = [];
    }
    this.eventHandlers[event].push(handler);
  }

  trigger(event, data) {
    if (this.eventHandlers[event]) {
      this.eventHandlers[event].forEach(handler => handler(data));
    }
  }

  // Disconnect
  disconnect() {
    if (this.subscription) {
      this.subscription.unsubscribe();
      this.subscription = null;
    }
    
    if (this.crashAnimationInterval) {
      clearInterval(this.crashAnimationInterval);
    }
  }

  // Send message to server
  sendMessage(action, data = {}) {
    if (this.subscription) {
      this.subscription.send({ action: action, ...data });
    }
  }
}

// Usage examples
document.addEventListener('DOMContentLoaded', () => {
  // Crash game
  const crashGame = new GenericGameClient('crash', 1, 123);
  crashGame.on('gameStart', (data) => {
    console.log('Crash game started!');
  });
  crashGame.on('gameEnd', (data) => {
    console.log('Crash game ended at:', data.crash_multiplier);
  });
  crashGame.connect();

  // Dice game (when implemented)
  // const diceGame = new GenericGameClient('dice', 1, 456);
  // diceGame.connect();

  // Roulette game (when implemented)
  // const rouletteGame = new GenericGameClient('roulette', 1, 789);
  // rouletteGame.connect();
});

// Verification function
function verifyGame(serverSeed, prevServerSeed, seedHash) {
  const calculatedHash = sha256(prevServerSeed + serverSeed);
  const isFair = calculatedHash === seedHash;
  
  alert(isFair ? 'Game is provably fair! ✅' : 'Game verification failed! ❌');
}

// SHA256 function (you'll need to include a crypto library)
function sha256(str) {
  return CryptoJS.SHA256(str).toString();
}
