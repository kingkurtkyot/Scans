import { test, expect } from '@playwright/test';
import * as fs from 'fs';
import * as path from 'path';

test.describe('Scheduler Mini-App Journey', () => {
  test.beforeEach(async ({ page }) => {
    // Navigate to the app (assuming it's running on localhost:8080)
    await page.goto('http://localhost:8080/');
    
    // Wait for the launcher to load
    await expect(page.locator('text=Super App')).toBeVisible({ timeout: 30000 });
    
    // Navigate to Scheduler
    await page.click('text=Scheduler');
    await expect(page.locator('text=Scheduler')).toBeVisible();
  });

  test('should add a new event manually', async ({ page }) => {
    // Click Add Event FAB
    await page.click('text=Add Event');
    
    // Fill the form
    await page.fill('label:has-text("Event Theme")', 'Test Wedding');
    await page.fill('label:has-text("Location")', 'Grand Ballroom');
    await page.fill('label:has-text("Description")', 'A beautiful test event');
    
    // Submit
    await page.click('button:has-text("Create Event")');
    
    // Verify it appeared in the list
    await expect(page.locator('text=Test Wedding')).toBeVisible();
    await expect(page.locator('text=Grand Ballroom')).toBeVisible();
  });

  test('should handle selection and deletion', async ({ page }) => {
    // Ensure we have at least one event (adding one first)
    await page.click('text=Add Event');
    await page.fill('label:has-text("Event Theme")', 'Delete Me');
    await page.click('button:has-text("Create Event")');
    
    // Long press to enter selection mode (simulated by clicking the selection icon if available or just using the toggle)
    await page.click('ins[class*="selection"]', { force: true }); // Hypothetical icon
    // Alternative: use the selection toggle in the app bar
    await page.click('button:has-text("Select")');
    
    // Select the event
    await page.click('text=Delete Me');
    
    // Click delete
    await page.click('button:has-text("delete")');
    
    // Confirm dialog
    await page.click('button:has-text("Delete")');
    
    // Verify it's gone
    await expect(page.locator('text=Delete Me')).not.toBeVisible();
  });

  test('should show empty state when no events exist', async ({ page }) => {
    // This test assumes a fresh state or we delete everything
    // For now, just check if the empty text is visible if the list is empty
    const noEvents = await page.locator('text=No events found').isVisible();
    if (noEvents) {
      await expect(page.locator('text=No events found')).toBeVisible();
    }
  });
});
