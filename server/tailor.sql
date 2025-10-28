CREATE TABLE `_mkJobs` (
	`id` INT(16) NOT NULL AUTO_INCREMENT,
	`license` VARCHAR(64) NOT NULL COLLATE 'utf8mb4_general_ci',
	`uuid` VARCHAR(64) NOT NULL COLLATE 'utf8mb4_general_ci',
	`name` VARCHAR(64) NOT NULL COLLATE 'utf8mb4_general_ci',
	`xp` INT(32) NULL DEFAULT '0',
	`advxp` INT(32) NULL DEFAULT '0',
	`wool` INT(32) NULL DEFAULT '0',
	`shirt` INT(32) NULL DEFAULT '0',
	`packaged` INT(32) NULL DEFAULT '0',
	`unlocked` INT(32) NULL DEFAULT '0',
	`autoenabled` INT(32) NULL DEFAULT '0',
	`driver` INT(32) NULL DEFAULT '0',
	`ironing` INT(32) NULL DEFAULT '0',
	`seamstress` INT(32) NULL DEFAULT '0',
	`delivery` INT(32) NULL DEFAULT '0',
    `lastdelivery` DATETIME NULL DEFAULT current_timestamp(),
	`waitingcash` INT(32) NULL DEFAULT '0',
	`meta` LONGTEXT NULL DEFAULT NULL COLLATE 'utf8mb4_bin',
	`lastUpdated` DATETIME NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
	PRIMARY KEY (`id`) USING BTREE,
	CONSTRAINT `meta` CHECK (json_valid(`meta`))
)
COLLATE='utf8mb4_general_ci'
ENGINE=InnoDB
AUTO_INCREMENT=8
;
