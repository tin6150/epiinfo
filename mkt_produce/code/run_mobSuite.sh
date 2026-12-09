#!/bin/bash

## mob_recon for Maddie/Market Produce, hoping resulting .fasta can be accepted by GenBank.  2026.12.06
## run complete, but have not started the submission process to genbank yet.

# use mob-typer (one of the tool in MOB-suite)  to determine ARG in plasmid vs chromosome
# https://github.com/phac-nml/mob-suite?tab=readme-ov-file#mge-detection

# run as: 
#   bash -x ./run_mobSuite.sh 2>&1 | tee run_mobSuite.TEE_OUT
# currently in weasle only, as couldn't get mod_init to run (as prep) to create DB in container.
# see OneNote for install instruction
# x-ref1: epiinfo.git//ecuador23_Tilden/run_mobSuite.sh
# x-ref2: epiinfo.git//irr_exp26/code/run_mobSuite.sh
# more notes in the x-ref files above


# info for ecuador23_Tilden ::
# mob_type took ~1.7 min per fasta (bacteria) with --num_threads 4
# Irr_Exp26 took ~5min per fasta, but likely --num_threads 1


setup () {

#DataDir=/global/scratch/users/tin/fc_graham/ecuador_2023_TJ/Sequences/Tilden/ALL
# DataDir=/mnt/c/tin/dataCache/shrimp_ec23/
#// DataDir=/global/home/users/tin/gs/dataCache/ChristopherLeBoaWGSdata_irrigation_exposure_2026/AI-5395_results/AI-5395_assembly
#DataDir=/mnt/c/tin/dataCache/ChristopherLeBoaWGSdata_irrigation_exposure_2026/AI-5395_results/AI-5395_assembly/  # weasel
DataDir=/mnt/c/tin/dataCache/MarketProduce_AI-12046_Maddie/AI-12046_assembly


cd $DataDir


} # __________________________________________________________________


run_mob_recon () {

	echo "random stuff might be useful for posterity.  pre run"
	date
	hostname
	pwd
	uname -a
	uptime
	echo "================"


	#module purge
	#module load gcc python java clang cmake     samtools #blast bowtie2  these not in el8 atm
	#module load bio/unicycler/0.5.0		# el8 placed in /global/software/rocky-8.x86_64/modfiles/apps/bio/


	echo "================"
	#for i in *_1.fq.gz


	# this script doesn't make the output dir in -o "assembled-sequences", unicycler mkdir it I suppose...

	# this has 55 files, but only used 44 seq.  oh well.
	#for i in *.fasta
	#for i in A*_1_1_assembly.fasta
	for i in A*_assembly.fasta
	#for i in AA*.fasta
	do
		string1="${i%.fasta}"  # this case basename $i .fasta has same result
		#echo ${string1}
		#/home/tin/.local/bin/mob_typer -i ${string1}.fasta  --out_file  ${string1}.MOBty.report.tsv  --num_threads 4 
		# echo running MOB-recon: /home/tin/.local/bin/mob_recon -i ${string1}.fasta  --outdir  ${string1}.MOBre/ --unicycler_contigs --num_threads 4 
		# /home/tin/.local/bin/mob_recon -i ${string1}.fasta  --outdir  ${string1}.MOBre/ --unicycler_contigs --num_threads 4 

		# for irr_exp26, trying to get info to update fasta header with chromosome vs plasmid as req by GenBank upload now
		#/home/tin/.local/bin/mob_recon -i ${string1}.fasta  --outdir  ${string1}.MOB_OUT/  -u
		/home/tin/.local/bin/mob_recon -i ${string1}.fasta  --outdir  ${string1}.MOB_OUT/  --unicycler_contigs --num_threads 4
		echo $?
		echo "----"
	done


	echo "~~ POST RUN ~~>>> random stuff might be useful for posterity.  post run"
	date
	hostname
	uname -a
	uptime
	echo "================"


	# Inside mob_out/, you will get:
	# • chromosome.fasta (all chromosomal contigs)
	# • plasmid_*.fasta (one FASTA per predicted plasmid cluster)
	# • contig_report.txt (a TSV mapping each contig_id to its molecule_type)

} # __________________________________________________________________




reconstitute_fasta_4genbank () {


	# Combine the split FASTA files (Simplest)

	# Since mob_recon has already separated the sequences into chromosome.fasta and plasmid_*.fasta, you can append the classification to the headers as you concatenate them:
	# Tag chromosome headers

	[[ -d annotAssembly4genbank ]] || mkdir annotAssembly4genbank

	#for i in A*_1_1_assembly.fasta; do
	for i in A*_assembly.fasta; do
		string1="${i%.fasta}"  # this case basename $i .fasta has same result

		#sed 's/^>.*$/& molecule_type=chromosome/' mob_out/chromosome.fasta > annotated_assembly.fasta
		sed 's/^>.*$/& [organism=Escherichia coli] [location=chromosome]/' ${string1}.MOB_OUT/chromosome.fasta > annotAssembly4genbank/${string1}.fasta 

		# Tag plasmid headers (if any plasmids were detected)
		#if ls mob_out/plasmid_*.fasta 1> /dev/null 2>&1; then
		if ls ${string1}.MOB_OUT/plasmid_*.fasta 1> /dev/null 2>&1; then
			#for f in mob_out/plasmid_*.fasta; do
			for f in ${string1}.MOB_OUT/plasmid_*.fasta; do
				cluster=$(basename "$f" .fasta)
				#sed "s/^>.*$/& molecule_type=plasmid cluster=${cluster}/" "$f" >> annotated_assembly.fasta
				sed "s/^>.*$/& [organism=Escherichia coli] [plasmid-name=unnamed_${cluster}]/" "$f" >> annotAssembly4genbank/${string1}.fasta
				# unnamed has 2 n!   see sed cmd in irr_exp26.  maybe can fix the sed above directly w/ fancier regex...++
			done
		fi

	done

}

#############################################################################
#############################################################################

main () {

	setup
	#run_mob_recon 
	reconstitute_fasta_4genbank

} # end main() ________________________________________________________________


main 
exit # 007

#############################################################################
#############################################################################
