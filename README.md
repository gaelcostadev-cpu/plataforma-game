# Neon Runner — 2D Platformer Game

## Project Overview

Neon Runner is a 2D arcade-style platformer where the player must collect all coins while avoiding enemies and dangerous obstacles.

## Technologies Used

- Godot Engine 4
- GDScript
- Godot 2D Physics Engine
- Collision detection and event-driven programming
- Godot UI components

## Game Features

- Horizontal player movement with acceleration and deceleration.
- Jumping and gravity-based physics.
- Platforms and dangerous obstacles.
- Collectible coins and a scoring system.
- Enemy patrol behavior.
- Game Over and victory screens.
- Restart functionality.

## Code Architecture

The project is divided into separate scripts to improve readability and maintainability. Player movement, enemy behavior, level generation, scoring, and game-state management are organized according to their respective responsibilities.

The game uses Godot's CharacterBody2D for player movement, StaticBody2D for platforms, and Area2D for collectibles and hazard detection.

## Controls

- A / Left Arrow: Move left
- D / Right Arrow: Move right
- Space / W / Up Arrow: Jump
- R: Restart after winning or losing

## Asset Sources

All visual elements in the base implementation are generated programmatically using Godot's native drawing and rendering components. No external assets are required.