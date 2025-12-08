   // 旋轉迷宮遊戲 

int gameState = 0;  // 0=開始畫面, 1=遊戲中, 2=獲勝
int currentLevel = 0;  // 當前關卡（0-5）
int totalLevels = 6;   // 總關卡數

float mazeAngle = 0;  // 迷宮旋轉角度
float targetAngle = 0;  // 目標角度(用於平滑控制)
float ballX, ballY;   // 球的位置

float ballVX = 0, ballVY = 0;  // 球的速度
float ballRadius = 15;
float gravity = 0.6;  // 增加重力
float friction = 0.93;  // 更滑
float rotationSpeed = 0.15;  // 旋轉靈敏度
float maxRotation = 4.5;  // 最大旋轉角度限制

int mazeSize = 500;
int cellSize = 50;
int cols, rows;

// 6 個關卡的迷宮資料
int[][][] levels = {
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
  
  // 第 2 關 - 你原本的迷宮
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
  
  // 第 3 關 - Z 字形
  {
    {1,1,1,1,1,1,1,1,1,1},
    {1,0,1,1,1,1,1,1,0,1},
    {1,0,0,0,0,0,0,0,0,1},
    {1,0,1,1,1,1,1,1,1,1},
    {1,0,0,0,0,0,0,0,0,1},
    {1,1,1,1,1,1,1,1,0,1},
    {1,0,0,0,0,0,0,0,0,1},
    {1,0,1,1,1,1,1,1,1,1},
    {1,0,0,0,0,0,0,0,0,1},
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
  
  // 第 6 關 - 終極挑戰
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
  }
};

// 用函數取得當前關卡的迷宮
int[][] getMaze() {
  return levels[currentLevel];
}
float startX = 75;
float startY = 75;
float endX = 425;
float endY = 425;

PFont font;

void setup() {
  size(800, 800);
  cols = getMaze()[0].length; 
  rows = getMaze().length;
  ballX = startX;
  ballY = startY;
  
  // 設定支援中文的字體
  font = createFont("Microsoft JhengHei", 32);  // 微軟正黑體
  textFont(font);
}

void draw() {
  background(20);
  
  if (gameState == 0) {
    drawStartScreen();
  } else if (gameState == 1) {
    drawGame();
  } else if (gameState == 2) {
    drawWinScreen();
  }
}

void drawStartScreen() {
  textAlign(CENTER, CENTER);
  
  // 標題
  fill(255, 200, 0);
  textSize(60);
  text("旋轉迷宮", width/2, 120);
  
  // 遊戲規則
  fill(255);
  textSize(24);
  text("遊戲規則", width/2, 200);
  
  textSize(30);
  fill(200);
  text("1. 使用方向鍵控制迷宮傾斜角度", width/2, 250);
  text("2. 讓黃色球從綠色起點滾到紅色終點", width/2, 300);
  text("3. 按 R 鍵可以隨時重置", width/2, 350);
 
  
  // 圖示說明
  fill(255);
  textSize(20);
  text("圖示說明", width/2, 420);
  
  // 綠色方塊 - 起點
  fill(0, 255, 0);
  noStroke();
  rectMode(CENTER);
  rect(width/2 - 100, 490, 35, 35);
  fill(255);
  textSize(18);
  text("起點", width/2 - 100, 535);
  
  // 紅色方塊 - 終點
  fill(255, 0, 0);
  rect(width/2 + 100, 490, 35, 35);
  fill(255);
  text("終點", width/2 + 100, 535);
  rectMode(CORNER);
  
  // 黃色球
  fill(255, 200, 0);
  noStroke();
  ellipse(width/2, 600, 30, 30);
  fill(255);
  textSize(18);
  text("你的球", width/2, 645);
  
  // 開始提示 - 閃爍效果
  if (frameCount % 60 < 30) {
    fill(255, 255, 0);
    textSize(32);
    text("按 Enter鍵 開始遊戲", width/2, 720);
  } else {
    fill(255, 255, 0, 150);
    textSize(28);
    text("按 Enter 鍵 開始遊戲", width/2, 720);
  }
}

void drawGame() {
  translate(width/2, height/2);
  
  // 平滑旋轉過渡
  mazeAngle = lerp(mazeAngle, targetAngle, 0.15);
  
  rotate(mazeAngle);
  
  drawMaze(); 
  updateBall();
  drawStartEnd();
  drawBall();
  checkWin();
  
  rotate(-mazeAngle);
  
  // 顯示控制資訊
  fill(255);
  textAlign(LEFT);
  textSize(16);
  text("方向鍵: 傾斜迷宮", -380, -360);
  text("R: 重置", -380, -335);
  text("角度: " + nf(degrees(mazeAngle), 1, 1) + "°", -380, -310);
  
  // 提示文字
  textAlign(RIGHT);
  fill(0, 255, 0);
  text("綠色方塊 = 起點", 380, -360);
  fill(255, 0, 0);
  text("紅色方塊 = 終點", 380, -335);
}

void drawMaze() {
  stroke(200);
  strokeWeight(2);
  fill(80);
  
  for (int i = 0; i < rows; i++) {
    for (int j = 0; j < cols; j++) {
      if (getMaze()[i][j] == 1)  {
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

void drawStartEnd() {
  // 起點 - 綠色方塊
  fill(0, 255, 0);
  stroke(255);
  strokeWeight(2);
  rectMode(CENTER);
  rect(startX - mazeSize/2, startY - mazeSize/2, 35, 35);
  
  // 終點 - 紅色方塊
  fill(255, 0, 0);
  rect(endX - mazeSize/2, endY - mazeSize/2, 35, 35);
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
  
  // 分開處理 X 和 Y 的碰撞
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
  
  // 限制球在迷宮範圍內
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
      if (getMaze()[row][col] == 1) {
        return true;
      }
    }
  }
  return false;
}

void checkWin() {
  float d = dist(ballX, ballY, endX, endY);
  if (d < 25) {
    currentLevel++;  // 進入下一關
    if (currentLevel >= totalLevels) {
      gameState = 2;  // 全部過關
    } else {
      resetGame();  // 下一關
    }
  }
}

void drawWinScreen() {
  textAlign(CENTER, CENTER);
  
  // 勝利標題
  fill(255, 215, 0);
  textSize(80);
  text("恭喜過關!", width/2, 200);
  fill(255);
  textSize(40);
  text("完成 " + totalLevels + " 個關卡！", width/2, 280);
  // 星星效果
  for (int i = 0; i < 50; i++) {
    float x = random(width);
    float y = random(height);
    float size = random(2, 8);
    fill(255, 255, 0, random(100, 255));
    noStroke();
    star(x, y, size);
  }
  
  // 重新開始提示
  fill(255);
  textSize(32);
  text("按 Enter 再玩一次", width/2, 500);
  text("按 ESC 回到主選單", width/2, 550);
  
  if (frameCount % 40 < 20) {
    fill(255, 255, 0);
    textSize(36);
    text("你贏了!", width/2, 350);
  }
}

void star(float x, float y, float size) {
  beginShape();
  for (int i = 0; i < 5; i++) {
    float angle = TWO_PI * i / 5 - PI/2;
    float sx = x + cos(angle) * size;
    float sy = y + sin(angle) * size;
    vertex(sx, sy);
    angle += PI / 5;
    sx = x + cos(angle) * size/2;
    sy = y + sin(angle) * size/2;
    vertex(sx, sy);
  }
  endShape(CLOSE);
}

void resetGame() {
  ballX = startX;
  ballY = startY;
  ballVX = 0;
  ballVY = 0;
  mazeAngle = 0;
  targetAngle = 0;
}
void fullReset() {
  resetGame();
  currentLevel = 0;  // 回到第一關
}

  void keyPressed() {
  println("按鍵偵測: key=" + key + " keyCode=" + keyCode + " gameState=" + gameState);
  
  // 開始畫面 - 按Enter開始
  if (gameState == 0) {
    if (key == ' ' || keyCode == 32 || key == ENTER || keyCode == ENTER) {
      gameState = 1;
      resetGame();
      println(">>> 遊戲開始!");
    }
  }
  
  // 遊戲中的控制
  else if (gameState == 1) {
    if (keyCode == LEFT) {
      targetAngle -= rotationSpeed;
    }
    if (keyCode == RIGHT) {
      targetAngle += rotationSpeed;
    }
    if (keyCode == UP) {
      targetAngle -= rotationSpeed;
    }
    if (keyCode == DOWN) {
      targetAngle += rotationSpeed;
    }
    
    // 限制最大旋轉角度
    targetAngle = constrain(targetAngle, -maxRotation, maxRotation);
    
    if (key == 'r' || key == 'R') {
      resetGame();
    }
  }
  
 // 勝利畫面
  else if (gameState == 2) {
    if (key == ENTER) {
      gameState = 1;
      fullReset();
    }
    if (keyCode == ESC) {
      key = 0;  // 防止關閉視窗
      gameState = 0;
    }
  }
}
