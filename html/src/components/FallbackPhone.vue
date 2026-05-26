<script setup>
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import { usePortraitLayout } from '../composables/usePortraitLayout'
import { nuiCall } from '../services/nui.js'

const props = defineProps({
  apps: {
    type: Array,
    default: () => [],
  },
})

const emit = defineEmits(['close'])

const activeApp = ref(null)
const gameTime = ref({ hours: 0, minutes: 0 })
const { isPortrait } = usePortraitLayout(true)

let clockTimer = null

const timeText = computed(() => {
  const hh = String(gameTime.value.hours).padStart(2, '0')
  const mm = String(gameTime.value.minutes).padStart(2, '0')
  return `${hh}:${mm}`
})

const shellStyle = {
  '--accentBg': 'rgba(192, 132, 252, 0.18)',
  '--accentBorder': 'rgba(192, 132, 252, 0.35)',
  '--accentGlow': 'rgba(192, 132, 252, 0.18)',
  '--accentWallpaperA': 'rgba(192, 132, 252, 0.24)',
  '--accentWallpaperB': 'rgba(99, 102, 241, 0.18)',
}

async function refreshGameTime() {
  const result = await nuiCall('getGameTime')
  if (result && typeof result.hours === 'number' && typeof result.minutes === 'number') {
    gameTime.value = { hours: result.hours, minutes: result.minutes }
  }
}

function openApp(app) {
  activeApp.value = app
}

function backToHome() {
  activeApp.value = null
}

function onWindowKeydown(event) {
  if (event.key === 'Escape') {
    if (activeApp.value) {
      backToHome()
      return
    }
    emit('close')
  }
}

onMounted(() => {
  window.addEventListener('keydown', onWindowKeydown)
  refreshGameTime()
  clockTimer = window.setInterval(refreshGameTime, 1000)
})

onBeforeUnmount(() => {
  window.removeEventListener('keydown', onWindowKeydown)
  if (clockTimer != null) {
    window.clearInterval(clockTimer)
  }
})
</script>

<template>
  <div class="phoneOverlay" aria-live="polite">
    <section class="phoneShell" role="dialog" aria-label="Phone" :style="shellStyle">
      <div class="phoneDevice" aria-hidden="true"></div>
      <div class="phoneBezel" aria-hidden="true"></div>

      <div class="phoneDisplay">
        <div class="phoneNotch" aria-hidden="true">
          <span class="earpiece"></span>
          <span class="camera"></span>
        </div>

        <header class="phoneTopBar">
          <div class="phoneTopBarStart">
            <button
              v-if="activeApp"
              class="phoneBack"
              type="button"
              aria-label="Back to home"
              @click="backToHome"
            >
              ←
            </button>
            <div class="phoneTime" aria-label="Time">{{ timeText }}</div>
          </div>
          <button class="phoneClose" type="button" aria-label="Close phone" @click="emit('close')">
            X
          </button>
        </header>

        <div class="phoneScreen" :class="{ phoneScreenPortrait: isPortrait }">
          <div class="phoneWallpaper" aria-hidden="true"></div>

          <div v-if="!activeApp" class="phoneContent">
            <div v-if="apps.length === 0" class="emptyState">No apps registered</div>
            <div v-else class="appGrid">
              <button
                v-for="app in apps"
                :key="app.key"
                type="button"
                class="appTile"
                @click="openApp(app)"
              >
                <img class="appIcon" :src="app.icon" :alt="app.name" />
                <span class="appName">{{ app.name }}</span>
              </button>
            </div>
          </div>

          <div v-else class="phoneContent phoneContentApp">
            <iframe
              class="appFrame ml-2 mr-2 mt-5 mb-5"
              :src="activeApp.ui"
              :title="activeApp.name"
              referrerpolicy="no-referrer"
            ></iframe>
          </div>
        </div>
      </div>
    </section>
  </div>
</template>

<style scoped>
.phoneOverlay {
  position: fixed;
  inset: 0;
  z-index: 9999;
  display: flex;
  align-items: flex-end;
  justify-content: flex-end;
  padding: 24px;
  pointer-events: none;
}

.phoneShell {
  pointer-events: auto;
  width: min(340px, calc(100vw - 48px));
  height: min(680px, calc(100vh - 48px));
  border-radius: 44px;
  border: 1px solid rgba(255, 255, 255, 0.12);
  background:
    radial-gradient(140% 160% at 15% 10%, rgba(255, 255, 255, 0.08), transparent 50%),
    linear-gradient(180deg, rgba(22, 23, 29, 0.92), rgba(10, 10, 14, 0.94));
  box-shadow:
    0 28px 80px rgba(0, 0, 0, 0.55),
    0 0 0 1px rgba(255, 255, 255, 0.06) inset,
    0 0 42px var(--accentGlow, rgba(192, 132, 252, 0.18));
  overflow: hidden;
  display: flex;
  flex-direction: column;
  padding: 10px;
  position: relative;
}

.phoneDevice {
  position: absolute;
  inset: 0;
  pointer-events: none;
}

.phoneDevice::before {
  content: '';
  position: absolute;
  inset: 0;
  border-radius: 44px;
  box-shadow:
    0 0 0 1px rgba(255, 255, 255, 0.05) inset,
    0 0 0 1px rgba(0, 0, 0, 0.35);
}

.phoneDevice::after {
  content: '';
  position: absolute;
  inset: 2px;
  border-radius: 42px;
  background: linear-gradient(180deg, rgba(255, 255, 255, 0.06), transparent 25%);
  opacity: 0.8;
  mix-blend-mode: screen;
}

.phoneBezel {
  position: absolute;
  inset: 10px;
  border-radius: 34px;
  pointer-events: none;
  background: linear-gradient(180deg, rgba(0, 0, 0, 0.55), rgba(0, 0, 0, 0.28));
  box-shadow:
    0 0 0 1px rgba(255, 255, 255, 0.08) inset,
    0 22px 50px rgba(0, 0, 0, 0.35);
}

.phoneDisplay {
  position: relative;
  z-index: 1;
  flex: 1 1 auto;
  border-radius: 30px;
  overflow: hidden;
  box-shadow:
    0 0 0 1px rgba(255, 255, 255, 0.06) inset,
    0 10px 30px rgba(0, 0, 0, 0.28);
  background: rgba(0, 0, 0, 0.35);
  display: flex;
  flex-direction: column;
}

.phoneNotch {
  position: absolute;
  top: 8px;
  left: 50%;
  transform: translateX(-50%);
  width: 148px;
  height: 26px;
  border-radius: 999px;
  background: rgba(0, 0, 0, 0.62);
  box-shadow:
    0 0 0 1px rgba(255, 255, 255, 0.06) inset,
    0 10px 20px rgba(0, 0, 0, 0.35);
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 10px;
  z-index: 3;
  pointer-events: none;
}

.earpiece {
  width: 46px;
  height: 6px;
  border-radius: 999px;
  background: rgba(255, 255, 255, 0.12);
  box-shadow: 0 0 0 1px rgba(0, 0, 0, 0.35) inset;
}

.camera {
  width: 10px;
  height: 10px;
  border-radius: 999px;
  background: radial-gradient(circle at 35% 35%, rgba(99, 102, 241, 0.65), rgba(0, 0, 0, 0.8) 60%);
  box-shadow:
    0 0 0 1px rgba(255, 255, 255, 0.08) inset,
    0 0 14px rgba(99, 102, 241, 0.22);
}

.phoneTopBar {
  height: 52px;
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 14px 14px 10px;
  border-bottom: 1px solid rgba(255, 255, 255, 0.08);
}

.phoneTopBarStart {
  display: inline-flex;
  align-items: center;
  gap: 8px;
}

.phoneTime {
  font-size: 13px;
  color: rgba(255, 255, 255, 0.78);
  font-variant-numeric: tabular-nums;
}

.phoneBack,
.phoneClose {
  width: 32px;
  height: 32px;
  border-radius: 10px;
  border: 1px solid rgba(255, 255, 255, 0.1);
  background: rgba(255, 255, 255, 0.06);
  color: rgba(255, 255, 255, 0.9);
  cursor: pointer;
}

.phoneBack:hover,
.phoneClose:hover {
  background: rgba(255, 255, 255, 0.1);
}

.phoneScreen {
  position: relative;
  flex: 1 1 auto;
  min-height: 0;
  padding: 8px 16px 16px;
  overflow: hidden;
  display: flex;
  flex-direction: column;
}

.phoneContent {
  position: relative;
  z-index: 1;
  flex: 1 1 auto;
  min-height: 0;
  overflow: auto;
}

.phoneContentApp {
  overflow: hidden;
  padding: 0;
}

.phoneWallpaper {
  position: absolute;
  inset: -40px;
  background:
    radial-gradient(700px 420px at 15% 10%, var(--accentWallpaperA, rgba(192, 132, 252, 0.24)), transparent 65%),
    radial-gradient(520px 360px at 95% 25%, var(--accentWallpaperB, rgba(99, 102, 241, 0.18)), transparent 60%),
    radial-gradient(520px 420px at 40% 105%, rgba(16, 185, 129, 0.1), transparent 60%),
    linear-gradient(180deg, rgba(17, 18, 24, 0.8), rgba(8, 8, 12, 0.92));
  filter: saturate(1.1) contrast(1.05);
}

.appGrid {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 14px 10px;
  padding: 12px 4px 8px;
}

.appTile {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8px;
  border: none;
  background: transparent;
  color: rgba(255, 255, 255, 0.92);
  cursor: pointer;
  padding: 0;
}

.appIcon {
  width: 58px;
  height: 58px;
  border-radius: 14px;
  object-fit: cover;
  box-shadow:
    0 10px 24px rgba(0, 0, 0, 0.35),
    0 0 0 1px rgba(255, 255, 255, 0.08) inset;
}

.appName {
  font-size: 11px;
  line-height: 1.2;
  text-align: center;
}

.emptyState {
  display: grid;
  place-items: center;
  height: 100%;
  color: rgba(255, 255, 255, 0.65);
  font-size: 14px;
}

.appFrame {
  width: calc(100% - 1rem);
  height: calc(100% - 2.5rem);
  margin: 1.25rem 0.5rem;
  border: 0;
  background: transparent;
}
</style>
