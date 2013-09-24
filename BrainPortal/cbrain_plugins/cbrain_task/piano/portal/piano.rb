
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

# A subclass of CbrainTask to launch Piano.
#
# Original author: Natacha Beck
class CbrainTask::Piano < PortalTask

  Revision_info=CbrainFileRevision[__FILE__] #:nodoc:

  def self.properties #:nodoc:
    { :use_parallelizer => true }
  end
  
  # Returns the scientific parameters common to all the PIANO
  # jobs we're about to launch
  def self.default_launch_args #:nodoc:
    {}
  end
  
  def before_form #:nodoc:
    params    = self.params

    collection_ids  = params[:interface_userfile_ids] || []
    collections     = Userfile.find_all_by_id(collection_ids)
    collections.each do |collection|
      cb_error "Error: the input collection for this task doesn't exist anymore." unless collection
      cb_error "Error: '#{collection.name}' does not seem to be a Piano Output collection." unless collection.is_a?(PianoInput)
    end 
    
    ""
  end

  def after_form #:nodoc:
    params = self.params

    collection_ids               = params[:interface_userfile_ids] || []
    output_name                  = params[:output_name]
    ref_region                   = params[:ref_region]
    pet_resolution               = params[:pet_resolution]
    grey_matter_correction       = params[:grey_matter_correction]
    fake_run_pianocollection_ids = params[:fake_run_pianocollection_ids] || []

    # Check output_name 
    self.params_errors.add(:output_name, "provided contains some unacceptable characters.") unless output_name.blank? || is_legal_output_name?(output_name)

    # Check other option
    self.params_errors.add(:ref_region,  "can't be blank")     if !ref_region.present?
    self.params_errors.add(:pet_resolution,  "can't be blank") if !pet_resolution.present?

    # Verify consistency between number of input collections and number of fake IDs
    piano_col_ids = fake_run_pianocollection_ids.gsub(/\s+/m, ' ').gsub(/^\s+|\s+$/m, '').split(" ") || false
    params[:fake_ids] = piano_col_ids
    self.params_errors.add(:fake_run_pianocollection_ids, "You need to enter one ID by input collection.") if 
      piano_col_ids && collection_ids.count != piano_col_ids.count
    
    ""
  end


  def final_task_list #:nodoc:
    params       = self.params

    output_name  = params[:output_name].presence   || ""
    ids          = params[:interface_userfile_ids] || []
    fake_run_ids = params[:fake_ids] || []
    
    task_list  = []
    ids.each do |id|
      task = self.dup # not .clone, as of Rails 3.1.10
      task.params[:interface_userfile_ids] = [ id ]
      task_list << task
    end

    # Adjust output_name foreach task
    task_list.each do |task|

      ids            = task.params[:interface_userfile_ids]
      userfile_names = Userfile.find(ids).map &:name
      input_name     = userfile_names[0]

      # Verify output_name
      local_output_name   = task.params[:output_name]
      if local_output_name.blank?
        local_output_name = input_name.split(/\./)[0]
        task.params[:output_name] = local_output_name
      end

      # Adjust description
      task.description  = (task.description.presence || "").strip
      task.description  = "PIANO on #{userfile_names.size} files" if task.description.blank? && userfile_names.size > 3
      task.description += "\n\n" if task.description.present?
      task.description += userfile_names.join(", ") if userfile_names.size <= 3

      # Fill fake_run_pianocollection_ids
      task.params[:fake_ids] = [fake_run_ids.shift]
    end

    task_list
  end

  
  def self.pretty_params_names #:nodoc:
    { :output_name    => 'Output name',
      :ref_region     => "Reference region",
      :pet_resolution => "PET processing resolution",
      :fake_run_pianocollection_ids => "IDs of pre-existing Piano Output"
    }
  end

  def untouchable_params_attributes #:nodoc:
    { :outfile_id => true, :t1 => true, :pet => true, :fake_ids => true  }
  end

end

