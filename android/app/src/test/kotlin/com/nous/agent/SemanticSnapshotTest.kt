package com.nous.agent

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class SemanticSnapshotTest {
    @Test
    fun `snapshot keeps actionable nodes bounded and compact`() {
        val builder = SemanticSnapshotBuilder(maxNodes = 2)

        assertTrue(builder.add("  Six\nbutton  ", null, "android.widget.Button", listOf(1, 2, 3, 4), listOf("click")))
        assertTrue(builder.add(null, null, "View", listOf(0, 0, 0, 0), emptyList()))
        assertTrue(builder.add("Multiply", "calculator:multiply", "Button", listOf(5, 6, 7, 8), listOf("click")))
        assertFalse(builder.add("Nine", null, "Button", listOf(9, 10, 11, 12), listOf("click")))

        val nodes = builder.build()
        assertEquals(2, nodes.size)
        assertEquals("Six button", nodes.first()["label"])
        assertEquals(listOf("click"), nodes.first()["actions"])
        assertTrue(builder.truncated)
    }
}
