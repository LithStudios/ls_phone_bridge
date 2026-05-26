<script setup>
import { onBeforeUnmount, onMounted, ref } from 'vue'
import { nuiCall, onNuiMessage } from './services/nui.js'
import FallbackPhone from './components/FallbackPhone.vue'

const isOpen = ref(false)
const apps = ref([])

let unsubscribe = null

onMounted(() => {
  nuiCall('phoneLinkReady')

  unsubscribe = onNuiMessage((message) => {
    if (message.action === 'open') {
      isOpen.value = true
      apps.value = Array.isArray(message.apps) ? message.apps : []
    }
    if (message.action === 'close') {
      isOpen.value = false
    }
    if (message.action === 'setApps') {
      apps.value = Array.isArray(message.apps) ? message.apps : []
    }
  })
})

onBeforeUnmount(() => {
  if (unsubscribe) unsubscribe()
})

async function handleClose() {
  isOpen.value = false
  await nuiCall('closePhone')
}
</script>

<template>
  <FallbackPhone v-if="isOpen" :apps="apps" @close="handleClose" />
</template>
