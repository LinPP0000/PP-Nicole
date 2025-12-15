// 旋轉迷宮遊戲 v1.4

int gameState = 0;
int selectedLevel = 0;
int currentLevel = 0;
int totalLevels = 12;
int menuSelection = 0;

float mazeAngle = 0;
float targetAngle = 0;
float ballX, ballY;
float ballVX = 0, ballVY = 0;
float ballRadius = 15;
float gravity = 0.6;
float friction = 0.93;
float rotationSpeed = 0.15;
float maxRotation = 4.5;

int mazeSize = 500;
int cellSize = 50;
int cols, rows;

float levelStartTime = 0;
float levelFinishTime = 0;
float[] levelTimeLimit = {15, 15, 15, 15, 15, 15, 25, 25, 30, 30, 35, 40};

float transitionTimer = 0;
float transitionDuration = 0.5;

int[][][] levels;
int[][][] bombPositions;
float[][] levelStarts;
float[][] levelEnds;

void initData() {
  levels = new int[][][] {
    // 第 1 關 - 簡單直線
    {
      {1,1,1,1,1,1,1,1,1,1},
      {1,0,0,0,0,0,0,0,0,1},
      {1,0,1,1,1,1,1,1,0,1},
      {1,0,0,0,0,0,0,0,0,1},
      {1,1,1,1,0,1,1,1,1,1},
      {1,0,0,0,0,0,0,0,0,1},
      {1,0,1,1,1,1,1,1,0,1},
      {1,0,0,0,0,0,0,0,0,1},
      {1,0,1,1,1,1,1,1,0,1},
      {1,1,1,1,1,1,1,1,1,1}
    },
    
    // 第 2 關 - 基礎迷宮
    {
      {1,1,1,1,1,1,1,1,1,1},
      {1,0,0,0,1,0,0,0,0,1},
      {1,0,1,0,1,0,1,1,0,1},
      {1,0,1,0,0,0,1,0,0,1},
      {1,0,1,1,1,0,1,0,1,1},
      {1,0,0,0,0,0,0,0,0,1},
      {1,1,1,0,1,1,1,1,0,1},
      {1,0,0,0,0,0,0,1,0,1},
      {1,0,1,1,1,1,0,0,0,1},
      {1,1,1,1,1,1,1,1,1,1}
    },
    
    // 第 3 關 - Z字形
    {
      {1,1,1,1,1,1,1,1,1,1},
      {1,0,0,0,0,0,0,0,0,1},
      {1,1,1,1,1,1,1,1,0,1},
      {1,0,0,0,0,0,0,0,0,1},
      {1,0,1,1,1,1,1,1,1,1},
      {1,0,0,0,0,0,0,0,0,1},
      {1,1,1,1,1,1,1,1,0,1},
      {1,0,0,0,0,0,0,0,0,1},
      {1,0,1,1,1,1,1,1,0,1},
      {1,1,1,1,1,1,1,1,1,1}
    },
    
    // 第 4 關 - 螺旋
    {
      {1,1,1,1,1,1,1,1,1,1},
      {1,0,0,0,0,0,0,0,0,1},
      {1,0,1,1,1,1,1,1,0,1},
      {1,0,1,0,0,0,0,1,0,1},
      {1,0,1,0,1,1,0,1,0,1},
      {1,0,1,0,1,0,0,1,0,1},
      {1,0,1,0,0,0,1,1,0,1},
      {1,0,1,1,1,1,1,1,0,1},
      {1,0,0,0,0,0,0,0,0,1},
      {1,1,1,1,1,1,1,1,1,1}
    },
    
    // 第 5 關 - 狹窄通道
    {
      {1,1,1,1,1,1,1,1,1,1},
      {1,0,1,0,1,0,1,0,1,1},
      {1,0,1,0,1,0,1,0,0,1},
      {1,0,0,0,1,0,1,1,0,1},
      {1,1,0,1,1,0,0,0,0,1},
      {1,0,0,0,0,0,1,1,0,1},
      {1,0,1,1,0,1,1,0,0,1},
      {1,0,1,0,0,0,0,0,1,1},
      {1,0,0,0,1,1,1,0,0,1},
      {1,1,1,1,1,1,1,1,1,1}
    },
    
    // 第 6 關 - 挑戰
    {
      {1,1,1,1,1,1,1,1,1,1},
      {1,0,0,0,1,0,0,0,0,1},
      {1,0,1,0,1,0,1,1,0,1},
      {1,0,1,0,0,0,1,0,0,1},
      {1,0,1,1,1,1,1,0,1,1},
      {1,0,0,0,0,0,0,0,0,1},
      {1,1,1,1,0,1,1,1,0,1},
      {1,0,0,0,0,1,0,0,0,1},
      {1,0,1,1,0,0,0,1,0,1},
      {1,1,1,1,1,1,1,1,1,1}
    },
    
    // 第 7 關 - 十字路口
    {
      {1,1,1,1,1,1,1,1,1,1},
      {1,0,0,0,0,1,0,0,0,1},
      {1,0,1,1,0,1,0,1,0,1},
      {1,0,1,0,0,0,0,1,0,1},
      {1,0,0,0,0,1,0,0,0,1},
      {1,1,1,1,1,1,0,1,1,1},
      {1,0,0,0,0,0,0,0,0,1},
      {1,0,1,1,1,0,1,1,0,1},
      {1,0,0,0,0,0,0,0,0,1},
      {1,1,1,1,1,1,1,1,1,1}
    },
    
    // 第 8 關 - 迷宮花園
    {
      {1,1,1,1,1,1,1,1,1,1},
      {1,0,0,0,0,0,0,0,0,1},
      {1,0,1,1,1,0,1,1,0,1},
      {1,0,1,0,0,0,0,1,0,1},
      {1,0,1,0,1,1,0,1,0,1},
      {1,0,0,0,1,1,0,0,0,1},
      {1,1,1,0,0,0,0,1,1,1},
      {1,0,0,0,1,1,0,0,0,1},
      {1,0,1,1,0,0,0,1,0,1},
      {1,1,1,1,1,1,1,1,1,1}
    },
    
    // 第 9 關 - 雙路選擇
    {
      {1,1,1,1,1,1,1,1,1,1},
      {1,0,0,0,1,1,1,0,0,1},
      {1,0,1,0,0,0,1,0,1,1},
      {1,0,1,1,1,0,1,0,0,1},
      {1,0,0,0,1,0,0,0,1,1},
      {1,1,1,0,1,1,1,0,0,1},
      {1,0,0,0,0,0,1,1,0,1},
      {1,0,1,1,1,0,0,0,0,1},
      {1,0,0,0,0,0,1,1,0,1},
      {1,1,1,1,1,1,1,1,1,1}
    },
    
    // 第 10 關 - 窄巷挑戰
    {
      {1,1,1,1,1,1,1,1,1,1},
      {1,1,1,1,1,1,1,1,0,1},
      {1,0,0,0,1,0,0,0,0,1},
      {1,0,1,0,1,0,1,1,1,1},
      {1,0,1,0,0,0,0,0,0,1},
      {1,0,1,1,1,1,1,1,0,1},
      {1,0,0,0,0,0,0,1,0,1},
      {1,1,1,1,1,1,0,1,0,1},
      {1,0,0,0,0,0,0,0,0,1},
      {1,1,1,1,1,1,1,1,1,1}
    },
    
    // 第 11 關 - 螺旋迷宮
    {
      {1,1,1,1,1,1,1,1,1,1},
      {1,0,0,0,0,0,0,0,0,1},
      {1,0,1,1,1,1,1,1,0,1},
      {1,0,1,0,0,0,0,1,0,1},
      {1,0,1,0,0,1,0,1,0,1},
      {1,0,1,0,1,0,0,1,0,1},
      {1,0,1,0,0,0,0,1,0,1},
      {1,0,1,1,0,1,1,1,0,1},
      {1,0,0,0,0,0,0,0,0,1},
      {1,1,1,1,1,1,1,1,1,1}
    },
    
    // 第 12 關 - 終極試煉
    {
      {1,1,1,1,1,1,1,1,1,1},
      {1,0,0,0,1,0,1,0,0,1},
      {1,0,1,0,1,0,1,0,1,1},
      {1,0,1,0,0,0,0,0,0,1},
      {1,0,1,1,1,0,1,1,0,1},
      {1,0,0,0,1,0,0,1,0,1},
      {1,1,1,0,1,1,0,1,0,1},
      {1,0,0,0,0,0,0,0,0,1},
      {1,0,1,1,1,1,1,1,0,1},
      {1,1,1,1,1,1,1,1,1,1}
    }
  };
  
  bombPositions = new int[][][] {
    {}, {}, {}, {}, {}, {},
    {{225, 225}},
    {{225, 175}, {225, 325}},
    {{325,375}},
    {{375,425}},
    {{275, 275}},
    {{175, 175}, {325, 325}}
  };
  
  levelStarts = new float[][] {
    {75, 75}, {75, 75}, {75, 75}, {75, 75}, {75, 75}, {75, 75},
    {75, 75}, {225, 75}, {75, 75}, {425, 75}, {75, 75}, {75, 75}
  };
  
  levelEnds = new float[][] {
    {425, 425}, {425, 425}, {425, 425}, {425, 425}, {425, 425}, {425, 425},
    {425, 425}, {225, 425}, {425, 425}, {75, 425}, {175, 275}, {425, 425}
  };
}

int[][] getMaze() { return levels[currentLevel]; }
float getStartX() { return levelStarts[currentLevel][0]; }
float getStartY() { return levelStarts[currentLevel][1]; }
float getEndX() { return levelEnds[currentLevel][0]; }
float getEndY() { return levelEnds[currentLevel][1]; }
int[][] getBombs() { return bombPositions[currentLevel]; }
float getTimeLimit() { return levelTimeLimit[currentLevel]; }

PFont font;

void setup() {
  size(800, 800);
  initData();
  cols = getMaze()[0].length; 
  rows = getMaze().length;
  ballX = getStartX();
  ballY = getStartY();
  font = createFont("Microsoft JhengHei", 32);
  textFont(font);
  levelStartTime = millis() / 1000.0;
}

void draw() {
  background(20);
  if (gameState == 0) drawStartScreen();
  else if (gameState == 1) drawLevelSelect();
  else if (gameState == 2) drawGame();
  else if (gameState == 3) drawLevelComplete();
  else if (gameState == 4) drawWinScreen();
  else if (gameState == 5) drawTimeUpScreen();
  else if (gameState == 6) drawBombHitScreen();
}

void drawStartScreen() {
  textAlign(CENTER, CENTER);
  fill(255, 200, 0);
  textSize(60);
  text("旋轉迷宮", width/2, 120);
  fill(255);
  textSize(24);
  text("遊戲規則", width/2, 200);
  textSize(30);
  fill(200);
  text("1. 使用方向鍵控制迷宮傾斜角度", width/2, 250);
  text("2. 讓黃色球從綠色起點滾到紅色終點", width/2, 300);
  text("3. 碰到紅色炸彈立即失敗", width/2, 350);
  text("4. 按 R 鍵可以隨時重置當前關卡", width/2, 400);
  fill(255);
  textSize(20);
  text("圖示說明", width/2, 470);
  fill(0, 255, 0);
  noStroke();
  rectMode(CENTER);
  rect(width/2 - 150, 540, 35, 35);
  fill(255);
  textSize(18);
  text("起點", width/2 - 150, 585);
  fill(255, 0, 0);
  rect(width/2, 540, 35, 35);
  fill(255);
  text("終點", width/2, 585);
  fill(50);
  stroke(255, 0, 0);
  strokeWeight(3);
  ellipse(width/2 + 150, 540, 25, 25);
  fill(255);
  noStroke();
  text("炸彈", width/2 + 150, 585);
  rectMode(CORNER);
  if (frameCount % 60 < 30) {
    fill(255, 255, 0);
    textSize(32);
    text("按 Enter 鍵進入關卡選擇", width/2, 680);
  }
}

void drawLevelSelect() {
  textAlign(CENTER, CENTER);
  fill(255, 200, 0);
  textSize(60);
  text("選擇關卡", width/2, 80);
  int c = 4;
  int r = 3;
  float buttonSize = 80;
  float spacing = 100;
  float startX = width/2 - (c * spacing) / 2 + spacing/2;
  float startY = 180;
  for (int i = 0; i < totalLevels; i++) {
    int col = i % c;
    int row = i / c;
    float x = startX + col * spacing;
    float y = startY + row * spacing;
    boolean isSelected = (i == selectedLevel && menuSelection == 0);
    if (isSelected) {
      fill(255, 200, 0);
      stroke(255, 255, 0);
      strokeWeight(4);
    } else {
      fill(80);
      stroke(150);
      strokeWeight(2);
    }
    rectMode(CENTER);
    rect(x, y, buttonSize, buttonSize, 10);
    fill(255);
    textSize(32);
    text(i + 1, x, y - 5);
    if (bombPositions[i].length > 0) {
      fill(255, 100, 100);
      textSize(14);
      text("💣×" + bombPositions[i].length, x, y + 25);
    }
  }
  rectMode(CORNER);
  if (menuSelection == 1) {
    fill(255, 200, 0);
    stroke(255, 255, 0);
    strokeWeight(4);
  } else {
    fill(80);
    stroke(150);
    strokeWeight(2);
  }
  rectMode(CENTER);
  rect(width/2, 530, 350, 60, 10);
  fill(255);
  textSize(24);
  text("從第 1 關開始連續挑戰", width/2, 530);
  rectMode(CORNER);
  fill(200);
  textSize(20);
  text("方向鍵選擇 | Enter 確認", width/2, 630);
  fill(150);
  textSize(18);
  text("按 ESC 返回主選單", width/2, 680);
}

void drawGame() {
  translate(width/2, height/2);
  mazeAngle = lerp(mazeAngle, targetAngle, 0.15);
  rotate(mazeAngle);
  drawMaze(); 
  drawBombs();
  updateBall();
  drawStartEnd();
  drawBall();
  checkWin();
  checkTimeUp();
  checkBombHit();
  rotate(-mazeAngle);
  fill(255);
  textAlign(LEFT);
  textSize(20);
  text("第 " + (currentLevel + 1) + " / " + totalLevels + " 關", -380, -360);
  float timeLeft = getTimeLimit() - (millis() / 1000.0 - levelStartTime);
  if (timeLeft < 5) fill(255, 0, 0);
  else if (timeLeft < 10) fill(255, 200, 0);
  else fill(100, 255, 100);
  textSize(24);
  text("剩餘: " + nf(max(0, timeLeft), 1, 1) + " 秒", -380, -330);
  fill(200);
  textSize(16);
  text("方向鍵: 傾斜", -380, -295);
  text("R: 重置", -380, -275);
  textAlign(RIGHT);
  fill(0, 255, 0);
  textSize(16);
  text("綠色 = 起點", 380, -360);
  fill(255, 0, 0);
  text("紅色 = 終點", 380, -335);
  if (getBombs().length > 0) {
    fill(255, 100, 100);
    text("避開炸彈！", 380, -310);
  }
}

void drawMaze() {
  stroke(200);
  strokeWeight(2);
  fill(80);
  for (int i = 0; i < rows; i++) {
    for (int j = 0; j < cols; j++) {
      if (getMaze()[i][j] == 1) {
        float x = j * cellSize - mazeSize/2;
        float y = i * cellSize - mazeSize/2;
        rect(x, y, cellSize, cellSize);
      }
    }
  }
  noFill();
  stroke(255);
  strokeWeight(4);
  rect(-mazeSize/2, -mazeSize/2, mazeSize, mazeSize);
}

void drawBombs() {
  int[][] bombs = getBombs();
  for (int i = 0; i < bombs.length; i++) {
    float bx = bombs[i][0] - mazeSize/2;
    float by = bombs[i][1] - mazeSize/2;
    fill(50);
    stroke(255, 0, 0);
    strokeWeight(3);
    ellipse(bx, by, 25, 25);
    stroke(255, 0, 0);
    strokeWeight(2);
    line(bx - 8, by - 8, bx + 8, by + 8);
    line(bx + 8, by - 8, bx - 8, by + 8);
  }
}

void drawStartEnd() {
  fill(0, 255, 0);
  stroke(255);
  strokeWeight(2);
  rectMode(CENTER);
  rect(getStartX() - mazeSize/2, getStartY() - mazeSize/2, 35, 35);
  fill(255, 0, 0);
  rect(getEndX() - mazeSize/2, getEndY() - mazeSize/2, 35, 35);
  rectMode(CORNER);
}

void drawBall() {
  fill(255, 200, 0);
  stroke(255, 150, 0);
  strokeWeight(2);
  ellipse(ballX - mazeSize/2, ballY - mazeSize/2, ballRadius * 2, ballRadius * 2);
}

void updateBall() {
  float gravX = sin(mazeAngle) * gravity;
  float gravY = cos(mazeAngle) * gravity;
  ballVX += gravX;
  ballVY += gravY;
  ballVX *= friction;
  ballVY *= friction;
  float oldX = ballX;
  float oldY = ballY;
  ballX += ballVX;
  if (checkCollision(ballX, ballY)) {
    ballX = oldX;
    ballVX *= -0.2;
  }
  ballY += ballVY;
  if (checkCollision(ballX, ballY)) {
    ballY = oldY;
    ballVY *= -0.2;
  }
  ballX = constrain(ballX, ballRadius, mazeSize - ballRadius);
  ballY = constrain(ballY, ballRadius, mazeSize - ballRadius);
}

boolean checkCollision(float x, float y) {
  int checkPoints = 8;
  for (int i = 0; i < checkPoints; i++) {
    float angle = TWO_PI * i / checkPoints;
    float checkX = x + cos(angle) * ballRadius;
    float checkY = y + sin(angle) * ballRadius;
    int col = int(checkX / cellSize);
    int row = int(checkY / cellSize);
    if (row >= 0 && row < rows && col >= 0 && col < cols) {
      if (getMaze()[row][col] == 1) return true;
    }
  }
  return false;
}

boolean checkBombCollision(float x, float y) {
  return false;
}

void checkWin() {
  if (dist(ballX, ballY, getEndX(), getEndY()) < 25) {
    levelFinishTime = millis() / 1000.0 - levelStartTime;
    gameState = 3;
    transitionTimer = millis() / 1000.0;
  }
}

void checkTimeUp() {
  if (getTimeLimit() - (millis() / 1000.0 - levelStartTime) <= 0) gameState = 5;
}

void checkBombHit() {
  int[][] bombs = getBombs();
  for (int i = 0; i < bombs.length; i++) {
    float bx = bombs[i][0];
    float by = bombs[i][1];
    if (dist(ballX, ballY, bx, by) < ballRadius + 12) {
      gameState = 6;
    }
  }
}

void drawLevelComplete() {
  textAlign(CENTER, CENTER);
  fill(100, 255, 100);
  textSize(60);
  text("第 " + (currentLevel + 1) + " 關完成！", width/2, 250);
  fill(255, 255, 100);
  textSize(40);
  text("用時: " + nf(levelFinishTime, 1, 2) + " 秒", width/2, 350);
  for (int i = 0; i < 30; i++) {
    float x = random(width);
    float y = random(height);
    float size = random(2, 6);
    fill(255, 255, 0, random(100, 255));
    noStroke();
    star(x, y, size);
  }
  if (millis() / 1000.0 - transitionTimer > transitionDuration) {
    currentLevel++;
    if (currentLevel >= totalLevels) gameState = 4;
    else {
      gameState = 2;
      resetGame();
    }
  }
}

void drawTimeUpScreen() {
  textAlign(CENTER, CENTER);
  fill(255, 50, 50);
  textSize(70);
  text("時間到！", width/2, 250);
  fill(255);
  textSize(32);
  text("第 " + (currentLevel + 1) + " 關挑戰失敗", width/2, 350);
  fill(200);
  textSize(24);
  text("按 Enter 返回關卡選擇", width/2, 500);
  text("按 R 重新挑戰本關", width/2, 550);
}

void drawBombHitScreen() {
  textAlign(CENTER, CENTER);
  fill(255, 0, 0);
  textSize(70);
  text("炸彈爆炸！", width/2, 250);
  fill(255);
  textSize(32);
  text("第 " + (currentLevel + 1) + " 關挑戰失敗", width/2, 350);
  fill(200);
  textSize(24);
  text("按 Enter 返回關卡選擇", width/2, 500);
  text("按 R 重新挑戰本關", width/2, 550);
}

void drawWinScreen() {
  textAlign(CENTER, CENTER);
  fill(255, 215, 0);
  textSize(80);
  text("全部通關！", width/2, 200);
  fill(255);
  textSize(40);
  text("恭喜完成 " + totalLevels + " 個關卡！", width/2, 280);
  for (int i = 0; i < 50; i++) {
    star(random(width), random(height), random(2, 8));
  }
  fill(255);
  textSize(32);
  text("按 Enter 返回關卡選擇", width/2, 500);
  text("按 ESC 回到主選單", width/2, 550);
  if (frameCount % 40 < 20) {
    fill(255, 255, 0);
    textSize(36);
    text("你是迷宮大師！", width/2, 380);
  }
}

void star(float x, float y, float size) {
  fill(255, 255, 0, random(100, 255));
  noStroke();
  beginShape();
  for (int i = 0; i < 5; i++) {
    float a = TWO_PI * i / 5 - PI/2;
    vertex(x + cos(a) * size, y + sin(a) * size);
    a += PI / 5;
    vertex(x + cos(a) * size/2, y + sin(a) * size/2);
  }
  endShape(CLOSE);
}

void resetGame() {
  ballX = getStartX();
  ballY = getStartY();
  ballVX = 0;
  ballVY = 0;
  mazeAngle = 0;
  targetAngle = 0;
  levelStartTime = millis() / 1000.0;
}

void fullReset() {
  currentLevel = 0;
  resetGame();
}

void keyPressed() {
  if (gameState == 0) {
    if (key == ENTER) gameState = 1;
  }
  else if (gameState == 1) {
    if (keyCode == LEFT) {
      if (menuSelection == 0) {
        selectedLevel--;
        if (selectedLevel < 0) selectedLevel = totalLevels - 1;
      }
    }
    if (keyCode == RIGHT) {
      if (menuSelection == 0) {
        selectedLevel++;
        if (selectedLevel >= totalLevels) selectedLevel = 0;
      }
    }
    if (keyCode == UP) menuSelection = 0;
    if (keyCode == DOWN) menuSelection = 1;
    if (key == ENTER) {
      gameState = 2;
      if (menuSelection == 1) fullReset();
      else {
        currentLevel = selectedLevel;
        resetGame();
      }
    }
    if (keyCode == ESC) {
      key = 0;
      gameState = 0;
    }
  }
  else if (gameState == 2) {
    if (keyCode == LEFT) targetAngle -= rotationSpeed;
    if (keyCode == RIGHT) targetAngle += rotationSpeed;
    if (keyCode == UP) targetAngle -= rotationSpeed;
    if (keyCode == DOWN) targetAngle += rotationSpeed;
    targetAngle = constrain(targetAngle, -maxRotation, maxRotation);
    if (key == 'r' || key == 'R') resetGame();
  }
  else if (gameState == 4) {
    if (key == ENTER) {
      gameState = 1;
      menuSelection = 0;
    }
    if (keyCode == ESC) {
      key = 0;
      gameState = 0;
    }
  }
  else if (gameState == 5 || gameState == 6) {
    if (key == ENTER || keyCode == ENTER) {
      gameState = 1;
      menuSelection = 0;
      selectedLevel = 0;
    }
    if (key == 'r' || key == 'R') {
      gameState = 2;
      resetGame();
    }
  }
}
