// Menyimpan posisi landasan roket di Bumi dan Bulan
int startPadX = 0;
int moonPadX = 0;

// Menyimpan koordinat roket, sudut miring roket, tinggi jelajah roket, dan kecepatan gerak roket
PVector pos = new PVector(0, 0);
float rocketAngle = 0;
float cruiseY;
float moveSpeed = 3.8;

// Menyimpan level permainan aktif dan batas level maksimum
int level = 1;
int maxLevel = 100;

// Menyimpan jarak tempuh ke Bulan, kecepatan scroll latar, dan target jarak tempuh
float worldScroll = 0;
float scrollSpeed = 2.6;
float targetScroll = 2200;

// Menyimpan posisi permukaan Bumi, posisi Bulan di layar, status tiba di Bulan, dan timer pendaratan
float earthGroundY;
float moonScreenY = -240;
boolean moonArrived = false;
int landingTimer = 0;

// Konstanta status state permainan dan state aktif saat ini
int WAITING = 1;
int RUNNING = 2;
int LANDING = 4;
int FINISHED = 3;
int state = WAITING;

// Menyimpan status menang/kalah pendaratan dan pesan akhir level
boolean winLanding = false;
String endMessage = "";

// Daftar objek aktif untuk asteroid, alien, dan partikel debu Bulan
ArrayList<Asteroid> asteroids;
ArrayList<Alien> aliens;
ArrayList<DustParticle> dust;

// Array untuk menyimpan posisi, ukuran, dan kecepatan jatuh bintang di latar belakang
float[] starX;
float[] starY;
float[] starSize;
float[] starSpeed;

// Timer interval kemunculan asteroid dan alien
float asteroidSpawnTimer = 0;
float alienSpawnTimer = 0;

// Kelas Asteroid: mengatur gerak jatuh, pantulan tepi layar, dan gambar bentuk meteor
class Asteroid {
  float x, y, r, vx, vy, rot, vRot;

  // Konstruktor Asteroid: menginisiasi posisi, ukuran, kecepatan gerak, dan rotasi awal
  Asteroid(float x, float y, float r, float speedBoost) {
    this.x = x;
    this.y = y;
    this.r = r;
    this.vx = random(-1.0 - speedBoost * 0.4, 1.0 + speedBoost * 0.4);
    this.vy = random(2.2, 4.0) + speedBoost;
    this.rot = random(TWO_PI);
    this.vRot = random(-0.04, 0.04);
  }
  
  // Update posisi meteor, sudut rotasi, dan pantulan jika menyentuh sisi layar kiri/kanan
  void update() {
    x += vx;
    y += vy;
    rot += vRot;
    if (x < r) {
      x = r;
      vx *= -1;
    } else if (x > width - r) {
      x = width - r;
      vx *= -1;
    }
  }

  // Menggambar poligon tidak beraturan sebagai bentuk meteor
  void display() {
    pushMatrix();
    translate(x, y);
    rotate(rot);
    fill(110, 105, 100);
    stroke(65, 60, 55);
    strokeWeight(1.5);
    beginShape();
    int pts = 8;
    for (int i = 0; i < pts; i++) {
      float ang = TWO_PI * i / pts;
      float rad = r * (0.8 + 0.25 * sin(i * 2.3));
      vertex(cos(ang) * rad, sin(ang) * rad);
    }
    endShape(CLOSE);
    popMatrix();
  }
}

// Kelas Alien: mengatur pergerakan mengejar roket dan tampilan visual UFO alien
class Alien {
  float x, y, r, speed, wobble;
  
  // Atur posisi awal, radius tabrakan, kecepatan mengejar, dan fase goyangan
  Alien(float x, float y, float chaseSpeed) {
    this.x = x;
    this.y = y;
    this.r = 16;
    this.speed = chaseSpeed;
    this.wobble = random(TWO_PI);
  }
  
  // Menggerakkan alien mendekati posisi roket (target) dengan efek goyangan dan batas area layar
  void update(PVector target) {
    wobble += 0.12;
    PVector dir = PVector.sub(target, new PVector(x, y));
    if (dir.mag() > 1) {
      dir.normalize();
      x += dir.x * speed + sin(wobble) * 0.7;
      y += dir.y * speed + cos(wobble) * 0.5;
    }
    x = constrain(x, r + 10, width - r - 10);
    y = constrain(y, 30, height - 30);
  }
  
  // Menggambar UFO alien lengkap dengan kubah transparan, kepala alien, dan lampu badan
  void display() {
    pushMatrix();
    translate(x, y);

    noStroke();
    fill(120, 245, 210, 210);
    arc(0, -2, 22, 18, PI, TWO_PI);

    fill(90, 220, 90);
    ellipse(0, -5, 10, 10);

    fill(155, 70, 210);
    stroke(235, 220, 255);
    strokeWeight(1.2);
    ellipse(0, 2, 32, 12);

    noStroke();
    fill(255, 230, 80);
    ellipse(-9, 2, 4, 4);
    ellipse(0, 3, 4, 4);
    ellipse(9, 2, 4, 4);

    popMatrix();
  }
}

// Kelas DustParticle: mengatur partikel debu yang mengepul saat roket mendarat di Bulan
class DustParticle {
  float x, y, vx, vy, size, alpha;
  
  // Konstruktor DustParticle: membuat partikel debu bulan dengan arah sebar kiri/kanan dan transparansi awal
  DustParticle(float x, float y, float dir) {
    this.x = x;
    this.y = y;
    this.vx = dir * random(0.8, 2.6);
    this.vy = random(-0.8, -0.1);
    this.size = random(4, 8);
    this.alpha = 210;
  }
  
  // Menggeser partikel debu, meredam kecepatan horizontal, dan memudarkan transparansinya
  void update() {
    x += vx;
    y += vy;
    vx *= 0.95;
    alpha -= 5;
  }

  // Menggambar partikel debu bulan selama masih terlihat
  void display() {
    if (alpha <= 0) return;
    noStroke();
    fill(210, 212, 220, alpha);
    ellipse(x, y, size, size);
  }
}

// Fungsi utama inisialisasi canvas, data bintang, parameter level, dan status awal permainan
void setup() {
  size(550, 550);
  cruiseY = height * 0.70;

  // Mengisi posisi, ukuran, dan kecepatan acak untuk seluruh bintang
  starX = new float[95];
  starY = new float[95];
  starSize = new float[95];
  starSpeed = new float[95];
  for (int i = 0; i < starX.length; i++) {
    starX[i] = random(width);
    starY[i] = random(height);
    starSize[i] = random(1, 2.8);
    starSpeed[i] = random(1.5, 4.5);
  }

  setupLevelParameters();
  reset();
}

// Mengatur kesulitan level (kecepatan scroll dan jarak tempuh target) berdasarkan level aktif
void setupLevelParameters() {
  level = constrain(level, 1, maxLevel);
  float t = (level - 1) / float(maxLevel - 1);
  scrollSpeed = lerp(2.5, 5.4, t);
  targetScroll = lerp(2100, 4200, t);
}

// Loop utama per frame: merender seluruh elemen visual dan menjalankan logika sesuai state permainan
void draw() {
  drawSkyAndStars();
  drawEarthAndStartPad();
  drawMoonAndLandingPad();
  drawAsteroids();
  drawAliens();
  drawRocket();
  updateAndDrawDust();
  drawHUD();

  // Menjalankan logika atau layar overlay sesuai state permainan aktif
  if (state == WAITING) {
    drawWaiting();
  } else if (state == RUNNING) {
    update();
  } else if (state == LANDING) {
    updateLandingAnimation();
  } else if (state == FINISHED) {
    drawFinished();
  }
}

// Mengubah warna langit dari biru Bumi ke luar angkasa serta menggambar dan menggerakkan bintang
void drawSkyAndStars() {
  // Menghitung progres perjalanan dari Bumi ke Bulan (0.0 sampai 1.0)
  float progress = constrain(worldScroll / targetScroll, 0, 1);
  
  // Palet warna langit dari atmosfer Bumi hingga ruang angkasa gelap
  color earthSky = color(120, 195, 255);
  color midSky = color(40, 105, 200);
  color spaceBg = color(10, 14, 32);
  color bgCol;
  
  // Interpolasi warna latar berdasarkan progres ketinggian
  if (progress < 0.35) {
    bgCol = lerpColor(earthSky, midSky, progress / 0.35);
  } else {
    bgCol = lerpColor(midSky, spaceBg, (progress - 0.35) / 0.65);
  }
  background(bgCol);
  
  // Memunculkan bintang secara bertahap saat keluar dari atmosfer dan menggerakkannya ke bawah
  float starAlpha = constrain(map(progress, 0.2, 0.75, 0, 255), 0, 255);
  if (starAlpha > 5) {
    noStroke();
    fill(255, 255, 240, starAlpha);
    for (int i = 0; i < starX.length; i++) {
      if (state == RUNNING || state == LANDING) {
        float speedFactor = (state == LANDING) ? 0.3 : (scrollSpeed / 2.6);
        starY[i] += starSpeed[i] * speedFactor;
        if (starY[i] > height) {
          starY[i] = 0;
          starX[i] = random(width);
        }
      }
      ellipse(starX[i], starY[i], starSize[i], starSize[i]);
    }
  }
}

// Menggambar permukaan tanah Bumi, lapisan tanah bawah, dan landasan peluncuran awal
void drawEarthAndStartPad() {
  if (earthGroundY > height + 90) return;

  noStroke();
  fill(65, 155, 70);
  rect(0, earthGroundY, width, 90);
  fill(95, 65, 40);
  rect(0, earthGroundY + 14, width, 76);

  fill(90);
  stroke(50);
  strokeWeight(1);
  rect(startPadX - 35, earthGroundY - 10, 70, 10);
  fill(255, 190, 0);
  noStroke();
  rect(startPadX - 25, earthGroundY - 14, 50, 4);
}

// Menggambar Bulan, kawah-kawahnya, dan pad pendaratan di bagian bawah Bulan
void drawMoonAndLandingPad() {
  if (moonScreenY < -160) return;

  pushMatrix();
  translate(moonPadX, moonScreenY);

  // Bulan bulat penuh
  fill(210, 212, 220);
  stroke(170, 173, 184);
  strokeWeight(2);
  ellipse(0, -45, 150, 150);

  // Kawah bulat di permukaan Bulan
  noStroke();
  fill(175, 178, 188);
  ellipse(-32, -62, 26, 26);
  ellipse(24, -72, 18, 18);
  ellipse(12, -28, 22, 22);
  ellipse(-24, -22, 14, 14);

  // Pad pendaratan di bagian bawah Bulan
  fill(70, 75, 85);
  stroke(240);
  strokeWeight(1.5);
  rect(-38, 28, 76, 9);
  fill(80, 220, 120);
  noStroke();
  rect(-26, 25, 52, 3);

  popMatrix();
}

// Menampilkan seluruh asteroid aktif yang ada di dalam daftar asteroids
void drawAsteroids() {
  for (Asteroid ast : asteroids) {
    ast.display();
  }
}

// Menampilkan seluruh alien aktif yang ada di dalam daftar aliens
void drawAliens() {
  for (Alien al : aliens) {
    al.display();
  }
}

// Menggambar roket, kemiringannya, serta nyala api pendorong saat terbang atau mendarat
void drawRocket() {
  pushMatrix();
  translate(pos.x, pos.y);
  rotate(rocketAngle);

  if (state == RUNNING || (state == LANDING && landingTimer < 24)) {
    float flameScale = (state == LANDING) ? map(landingTimer, 0, 24, 0.75, 0.1) : 1.0;
    for (int i = 4; i >= 0; i--) {
      noStroke();
      fill(255, i * 45, 0, 215);
      ellipse(0, 28, i * 3.6 * flameScale, i * 8.5 * flameScale);
    }
  }

  fill(215, 55, 55);
  stroke(40);
  strokeWeight(1.2);
  triangle(-10, 6, -20, 22, -10, 20);
  triangle(10, 6, 20, 22, 10, 20);

  fill(242, 244, 248);
  beginShape();
  vertex(0, -25);
  vertex(10, -8);
  vertex(10, 20);
  vertex(-10, 20);
  vertex(-10, -8);
  endShape(CLOSE);

  fill(215, 55, 55);
  beginShape();
  vertex(0, -25);
  vertex(7.5, -12);
  vertex(-7.5, -12);
  endShape(CLOSE);

  fill(70, 165, 245);
  stroke(40);
  strokeWeight(1.2);
  ellipse(0, -2, 8, 8);

  fill(90, 95, 105);
  rect(-6, 20, 12, 4);

  popMatrix();
}

// Memperbarui, menggambar, dan menghapus partikel debu yang sudah memudar sepenuhnya
void updateAndDrawDust() {
  for (int i = dust.size() - 1; i >= 0; i--) {
    DustParticle p = dust.get(i);
    p.update();
    p.display();
    if (p.alpha <= 0) {
      dust.remove(i);
    }
  }
}

// Menggambar panel informasi (HUD) berupa level, persentase jarak, dan status peringatan
void drawHUD() {
  int pct = int(constrain((worldScroll / targetScroll) * 100, 0, 100));
  fill(255, 235);
  stroke(30);
  strokeWeight(1);
  rect(10, 10, 215, 44, 6);

  fill(15);
  noStroke();
  textAlign(LEFT, TOP);
  textSize(13);
  text("Level: " + level + " / " + maxLevel + "   |   Jarak: " + pct + "%", 18, 16);
  textSize(11);
  if (state == LANDING) {
    fill(20, 120, 70);
    text("Mendarat... pasin ke pad (A/D atau Panah)!", 18, 34);
  } else if (level >= 5) {
    fill(160, 35, 190);
    text("Peringatan: Alien aktif mengejar!", 18, 34);
  } else {
    fill(70);
    text("Alien muncul mulai Level 5", 18, 34);
  }
}

// Memperbarui logika permainan saat fase RUNNING: kontrol roket, scroll, spawn rintangan, tabrakan, dan kedatangan Bulan
void update() {
  float vx = 0;
  float vy = 0;
  float targetTilt = 0;

  if (keyPressed) {
    if (key == 'a' || key == 'A' || keyCode == LEFT) {
      vx -= moveSpeed;
      targetTilt = -0.18;
    }
    if (key == 'd' || key == 'D' || keyCode == RIGHT) {
      vx += moveSpeed;
      targetTilt = 0.18;
    }
    if (key == 'w' || key == 'W' || keyCode == UP) {
      vy -= moveSpeed;
    }
    if (key == 's' || key == 'S' || keyCode == DOWN) {
      vy += moveSpeed;
    }
  }

  rocketAngle = lerp(rocketAngle, targetTilt, 0.25);

  pos.x = constrain(pos.x + vx, 24, width - 24);
  pos.y = constrain(pos.y + vy, 80, height - 30);

  if (pos.y > cruiseY && !(keyPressed && (key == 's' || key == 'S' || keyCode == DOWN))) {
    pos.y = max(cruiseY, pos.y - 3.0);
  }

  if (worldScroll < targetScroll) {
    float step = min(scrollSpeed, targetScroll - worldScroll);
    worldScroll += step;
    earthGroundY += step;
  }

  float t = (level - 1) / float(maxLevel - 1);

  if (worldScroll < targetScroll - 280) {
    asteroidSpawnTimer += 1;
    float spawnInterval = lerp(44, 16, t);
    if (asteroidSpawnTimer >= spawnInterval) {
      asteroidSpawnTimer = 0;
      float speedBoost = lerp(0.0, 2.6, t);
      asteroids.add(new Asteroid(random(45, width - 45), -25, random(14, 24), speedBoost));
    }
  }

  if (level >= 5 && worldScroll < targetScroll - 320) {
    alienSpawnTimer += 1;
    int maxAliens = min(6, 1 + (level - 5) / 18);
    float alienInterval = lerp(180, 75, t);
    if (aliens.size() < maxAliens && alienSpawnTimer >= alienInterval) {
      alienSpawnTimer = 0;
      float spawnX = (random(1) < 0.5) ? random(30, 120) : random(width - 120, width - 30);
      float chaseSpeed = lerp(1.25, 2.85, t);
      aliens.add(new Alien(spawnX, random(40, 160), chaseSpeed));
    }
  }

  for (int i = asteroids.size() - 1; i >= 0; i--) {
    Asteroid ast = asteroids.get(i);
    ast.update();

    if (dist(pos.x, pos.y, ast.x, ast.y) < ast.r + 13) {
      winLanding = false;
      endMessage = "Kena asteroid di Level " + level + "!";
      state = FINISHED;
      return;
    }

    if (ast.y > height + 50) {
      asteroids.remove(i);
    }
  }

  for (int i = aliens.size() - 1; i >= 0; i--) {
    Alien al = aliens.get(i);
    al.update(pos);

    if (dist(pos.x, pos.y, al.x, al.y) < al.r + 14) {
      winLanding = false;
      endMessage = "Tertangkap alien di Level " + level + "!";
      state = FINISHED;
      return;
    }
  }

  float moonTargetY = 145;
  if (worldScroll >= targetScroll - 340 && !moonArrived) {
    moonScreenY += 2.2;
    if (moonScreenY >= moonTargetY) {
      moonScreenY = moonTargetY;
      moonArrived = true;
    }
  }

  if (moonArrived) {
    aliens.clear();
    landingTimer = 0;
    state = LANDING;
  }
}

// Mengatur animasi pendaratan roket ke pad Bulan, pergeseran horizontal pemain, efek debu, dan evaluasi menang/kalah
void updateLandingAnimation() {
  float padSurfaceY = moonScreenY + 25;
  float targetCenterY = padSurfaceY + 25;

  // Player bisa menggeser roket kiri-kanan untuk mengepasin pad Bulan
  float vx = 0;
  if (keyPressed) {
    if (key == 'a' || key == 'A' || keyCode == LEFT) {
      vx -= moveSpeed * 0.85;
    }
    if (key == 'd' || key == 'D' || keyCode == RIGHT) {
      vx += moveSpeed * 0.85;
    }
  }
  pos.x = constrain(pos.x + vx, 24, width - 24);

  // Balik badan perlahan ke PI (180 derajat)
  float angleDiff = PI - rocketAngle;
  if (abs(angleDiff) > 0.01) {
    rocketAngle += angleDiff * 0.04;
  } else {
    rocketAngle = PI;
  }

  // Bergerak halus (bukan teleport) menuju targetCenterY di atas pad Bulan
  float dy = targetCenterY - pos.y;
  if (abs(dy) > 0.8) {
    float smoothStepY = constrain(dy * 0.035, -1.6, 1.6);
    pos.y += smoothStepY;
  } else {
    pos.y = targetCenterY;
  }

  // Baru hitung waktu settled & efek debu saat roket benar-benar tiba di pad dan sudutnya sudah balik
  boolean reachedPadY = abs(pos.y - targetCenterY) <= 1.0;
  boolean flipped = abs(PI - rocketAngle) <= 0.12;

  if (reachedPadY && flipped) {
    pos.y = targetCenterY;
    rocketAngle = PI;

    if (landingTimer < 20) {
      dust.add(new DustParticle(pos.x, padSurfaceY, -1));
      dust.add(new DustParticle(pos.x, padSurfaceY, 1));
    }
    landingTimer++;

    if (landingTimer >= 50) {
      if (abs(pos.x - moonPadX) <= 42) {
        winLanding = true;
        if (level < maxLevel) {
          endMessage = "Mendarat di Level " + level + "! Naik ke Level " + (level + 1);
        } else {
          endMessage = "Tamat! Semua 100 Level berhasil ditaklukkan!";
        }
      } else {
        winLanding = false;
        endMessage = "Meleset dari pad Bulan di Level " + level + "!";
      }
      state = FINISHED;
    }
  }
}

// Mereset posisi roket, landasan, jarak tempuh, timer, serta daftar objek untuk memulai ulang level
void reset() {
  setupLevelParameters();

  startPadX = int(random(65, width - 65));
  moonPadX = int(random(85, width - 85));

  earthGroundY = height - 55;
  pos = new PVector(startPadX, earthGroundY - 39);
  rocketAngle = 0;

  worldScroll = 0;
  moonScreenY = -240;
  moonArrived = false;
  landingTimer = 0;
  asteroidSpawnTimer = 0;
  alienSpawnTimer = 0;

  winLanding = false;
  endMessage = "";
  asteroids = new ArrayList<Asteroid>();
  aliens = new ArrayList<Alien>();
  dust = new ArrayList<DustParticle>();
}

// Memulai permainan dari kondisi menunggu atau melanjutkan ke level berikutnya / mengulang level saat selesai
void triggerStartOrNext() {
  if (state == WAITING) {
    state = RUNNING;
  } else if (state == FINISHED) {
    if (winLanding && level < maxLevel) {
      level++;
    }
    reset();
    state = RUNNING;
  }
}

// Menampilkan kotak dialog instruksi sebelum permainan dimulai (state WAITING)
void drawWaiting() {
  fill(255);
  stroke(0);
  strokeWeight(2);
  rectMode(CENTER);
  rect(width / 2, height / 2, 330, 92, 8);
  rectMode(CORNER);

  fill(0);
  noStroke();
  textAlign(CENTER, CENTER);
  textSize(15);
  text("Level " + level + " — Klik atau Spasi untuk mulai", width / 2, height / 2 - 20);
  textSize(12);
  text("Kontrol: WASD atau Panah (pasin roket ke pad Bulan)", width / 2, height / 2 + 2);
  text("Tekan R kapan saja untuk kembali ke Level 1", width / 2, height / 2 + 22);
}

// Menampilkan kotak hasil akhir level (menang/kalah) beserta opsi lanjut atau coba lagi (state FINISHED)
void drawFinished() {
  fill(255);
  stroke(0);
  strokeWeight(2);
  rectMode(CENTER);
  rect(width / 2, height / 2, 350, 94, 8);
  rectMode(CORNER);

  fill(winLanding ? color(20, 140, 60) : color(190, 35, 35));
  noStroke();
  textAlign(CENTER, CENTER);
  textSize(14);
  text(endMessage, width / 2, height / 2 - 16);

  fill(30);
  textSize(12);
  String actionText = winLanding && level < maxLevel
    ? "Klik atau Spasi untuk lanjut ke Level " + (level + 1)
    : "Klik atau Spasi untuk coba lagi Level " + level;
  text(actionText, width / 2, height / 2 + 12);
}

// Menangani klik mouse untuk memulai atau melanjutkan permainan
void mousePressed() {
  triggerStartOrNext();
}

// Menangani input tombol keyboard: Spasi untuk mulai/lanjut dan R untuk reset ke Level 1
void keyPressed() {
  if (key == ' ') {
    triggerStartOrNext();
  } else if (key == 'r' || key == 'R') {
    level = 1;
    reset();
    state = WAITING;
  }
}
