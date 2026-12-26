package io.github.denlopen.mileward

import androidx.core.content.FileProvider

/** Serves the backup being shared. Its own class, so it can't clash with a plugin's provider. */
class BackupProvider : FileProvider()
