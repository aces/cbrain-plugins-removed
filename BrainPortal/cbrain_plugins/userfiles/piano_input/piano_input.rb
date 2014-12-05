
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

# A FileCollection to model a Piano input.
class PianoInput < FileCollection

  Revision_info=CbrainFileRevision[__FILE__] #:nodoc:
  
  def self.pretty_type #:nodoc:
    "PIANO PET Input"
  end

  def get_t1_pet #:nodoc:

    t1_file, pet_file = "",""
    list_files = self.list_files(".", :file).map {|f| f.name}
    cb_error "Piano input must contain exactly 2 files: 1 t1 and 1 PET" if list_files.count != 2
    t1_file, pet_file = "", ""
    list_files.each do |f|
      f =~ /t1.mnc/i ? t1_file = f : pet_file = f
    end

    cb_error "Piano input must contain exactly 2 files: 1 t1 and 1 PET" if t1_file.blank? || pet_file.blank?
    
    return t1_file, pet_file
  end
  
end

