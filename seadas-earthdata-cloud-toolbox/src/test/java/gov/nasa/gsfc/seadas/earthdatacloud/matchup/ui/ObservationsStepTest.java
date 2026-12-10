package gov.nasa.gsfc.seadas.earthdatacloud.matchup.ui;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;

import java.io.File;
import java.nio.file.Files;
import java.nio.file.Path;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

/** The Resume a run dialog: records only, and a run's results folder stands for its record. */
class ObservationsStepTest {

    @Test
    void theDialogShowsRecordsAndOrdinaryFoldersOnly(@TempDir Path dir) throws Exception {
        File record = Files.writeString(dir.resolve("cruise.matchup-run.json"), "{}").toFile();
        File results = Files.createDirectory(dir.resolve("cruise.matchup-run.json.results")).toFile();
        File second = Files.writeString(dir.resolve("cruise.matchup-run-2.json"), "{}").toFile();
        File other = Files.createDirectory(dir.resolve("cruises")).toFile();
        File json = Files.writeString(dir.resolve("settings.json"), "{}").toFile();
        File seabass = Files.writeString(dir.resolve("cruise.sb"), "").toFile();

        assertTrue(ObservationsStep.RECORDS.accept(record));
        assertTrue(ObservationsStep.RECORDS.accept(second));
        assertTrue(ObservationsStep.RECORDS.accept(other));
        assertFalse(ObservationsStep.RECORDS.accept(results), "a run's results folder holds only downloads");
        assertFalse(ObservationsStep.RECORDS.accept(json));
        assertFalse(ObservationsStep.RECORDS.accept(seabass));
    }

    @Test
    void aResultsFolderStandsForItsRecord(@TempDir Path dir) throws Exception {
        File record = Files.writeString(dir.resolve("cruise.matchup-run.json"), "{}").toFile();
        File results = Files.createDirectory(dir.resolve("cruise.matchup-run.json.results")).toFile();
        File orphan = Files.createDirectory(dir.resolve("gone.matchup-run.json.results")).toFile();
        File named = Files.createDirectory(dir.resolve("photos.results")).toFile();

        assertEquals(record, ObservationsStep.recordFor(results));
        assertNull(ObservationsStep.recordFor(orphan), "no record beside it: an ordinary folder");
        assertNull(ObservationsStep.recordFor(named));
        assertNull(ObservationsStep.recordFor(record));
        assertNull(ObservationsStep.recordFor(null));
        assertTrue(ObservationsStep.RECORDS.accept(orphan));
    }
}
