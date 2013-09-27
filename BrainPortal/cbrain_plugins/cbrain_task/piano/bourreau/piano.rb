
#
# CBRAIN Project
#
# Copyright (C) 2008-2012
# The Royal Institution for the Advancement of Learning
# McGill University
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <http://www.gnu.org/licenses/>.  
#

# A subclass of ClusterTask to run Piano.
#
# Original author: Natacha Beck
class CbrainTask::Piano < ClusterTask

  Revision_info=CbrainFileRevision[__FILE__] #:nodoc:

  def setup #:nodoc:
    collection_ids = params[:interface_userfile_ids] || []

    collections    = Userfile.find_all_by_id(collection_ids)
    if collections.count > 1
      self.addlog("You can only launch PIANO on 1 collection.")
      return false
    end
    
    collections.each do |col|
      self.addlog("Preparing input collection '#{col.name}'")
      col.sync_to_cache

      # Verify if the collection contain 1 t1 and 1 PET
      t1_file, pet_file = col.get_t1_pet
      params[:t1]  = t1_file
      params[:pet] = pet_file

      # cache_full_path and create safe_symlink
      cache_path = col.cache_full_path
      self.safe_symlink(cache_path, col.name)
    end
    
    # safe_mkdir("piano_out",0700) # may already exist
    true
  end

  def cluster_commands #:nodoc:
    params       = self.params

    # Fix for multiple run
    t1           = params[:t1]
    pet          = params[:pet]

    out_relpath  = output_name_relpath
    FileUtils.remove_entry("#{out_relpath}",true)

    # find fake_id for output FileCollection
    fake_out  = Userfile.find(:all, :conditions => ['name LIKE ?', "%#{out_relpath}_n%"]).first ||  Userfile.find(:all, :conditions => ['name LIKE ?', "%adni_002_S_1155_BL_n%"]).first
    fake_id   = fake_out.id 
    pcol      = FileCollection.find(fake_id)
    pcol.sync_to_cache
    pcol_path = pcol.cache_full_path
    FileUtils.cp_r(pcol_path,"#{out_relpath}")
    
    # TODO Replace with real command 
    [
      "echo Running PIANO",
      "echo piano.pl #{t1} #{pet} #{out_relpath}",
      "sleep 5"
    ]
  end

  def save_results #:nodoc:
    params       = self.params
    
    # Define dp 
    file_ids   = params[:interface_userfile_ids] || []
    files      = Userfile.find_all_by_id(file_ids)
    self.results_data_provider_id ||= files[0].data_provider_id

    # Where we find this subject's results
    output_name = params[:output_name]
    output      = output_name_relpath

    # Let's make sure it ran OK, test #1
    unless File.directory?(output)
      self.addlog("Error: this PIANO run did not complete successfully.")
      self.addlog("We couldn't find the result subdirectory '#{output}' !")
      return false # Failed On Cluster
    end

    params[:outfile_ids] = []
    # Create and save minc file
    list_files = Dir.glob("#{output}/*")
    list_files.each do |f|
      next if f !~ /.mnc$/
      new_name = f.gsub(/.mnc$/,"-#{self.run_id}.mnc")
      new_name = File.basename(new_name)
      outfile = safe_userfile_find_or_new(MincFile,
        :name             => new_name,
        :data_provider_id => self.results_data_provider_id
      )
      outfile.save!
      outfile.cache_copy_from_local_file("#{f}")
      
      self.addlog_to_userfiles_these_created_these( files , [ outfile ] )
      self.addlog("Saved result file #{output_name}")
      outfile.move_to_child_of(files[0])
      params[:outfile_ids] << outfile.id
    end


    
    # Create and save outfile collection
    output_name  += "-#{self.run_id}"
    outfile = safe_userfile_find_or_new(PianoOutput,
      :name             => output_name,
      :data_provider_id => self.results_data_provider_id
    )
    outfile.save!
    outfile.cache_copy_from_local_file(output)

    self.addlog_to_userfiles_these_created_these( files , [ outfile ] )
    self.addlog("Saved result file #{output_name}")


    
    params[:outfile_ids] << outfile.id
    outfile.move_to_child_of(files[0])

    true
  end

  def output_name_relpath
    output_name  = params[:output_name] || []
  end
end

